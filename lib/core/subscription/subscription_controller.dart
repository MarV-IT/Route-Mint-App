import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../preferences/user_preferences.dart';
import '../storage/account_data_store.dart';
import 'purchase_gateway.dart';
import 'revenuecat_gateway.dart';
import 'subscription_config.dart';
import 'subscription_models.dart';

/// The one place that knows whether Pro is on.
///
/// It follows the app's account, asks the store at start and whenever the
/// app comes back to the foreground, asks again shortly after an attempt
/// that failed, and keeps the last confirmed answer per account on the
/// device so Pro neither flickers at launch nor drops while offline.
/// Listeners are told whenever [isPremium] or [state] change.
class SubscriptionController extends ChangeNotifier {
  SubscriptionController({
    PurchaseGateway? gateway,
    DateTime Function()? clock,
    this.isTestStore = false,
    List<Duration> refreshRetryDelays = defaultRefreshRetryDelays,
  }) : _gateway = gateway,
       _clock = clock ?? DateTime.now,
       _refreshRetryDelays = refreshRetryDelays;

  /// Uses RevenueCat when this build has a key for the platform, and no
  /// store at all otherwise.
  factory SubscriptionController.fromConfig() => SubscriptionController(
    isTestStore: SubscriptionConfig.isTestStore,
    gateway: SubscriptionConfig.storeEnabled
        ? RevenueCatGateway(
            apiKey: SubscriptionConfig.apiKey,
            entitlementId: SubscriptionConfig.entitlementId,
          )
        : null,
  );

  /// Kept apart from user preferences on purpose: preferences travel in
  /// backups, and a backup must never carry Pro to another device.
  static const snapshotKey = 'subscription_snapshot';

  /// Saved for an account from the moment a guest who had Pro signs in to
  /// it, so [purchaseLeftWithGuest] is not lost when the app is closed.
  /// Kept apart from user preferences for the same reason as [snapshotKey].
  static const guestPurchaseKey = 'subscription_guest_purchase';

  /// How long to wait before each new attempt after the store could not be
  /// asked, or has not confirmed a payment yet. Past the last one, the next
  /// look is the next return to the app.
  static const defaultRefreshRetryDelays = [
    Duration(seconds: 10),
    Duration(seconds: 30),
    Duration(seconds: 90),
  ];

  final PurchaseGateway? _gateway;
  final DateTime Function() _clock;
  final List<Duration> _refreshRetryDelays;
  final bool isTestStore;

  SubscriptionState _state = SubscriptionState.none;
  AccountDataScope? _scope;
  AccountDataScope? _connectedScope;
  StreamSubscription<SubscriptionState>? _updates;
  Future<void>? _queue;
  Timer? _refreshRetry;
  int _generation = 0;
  bool _started = false;
  bool _lastPremium = false;
  bool _disposed = false;
  bool _handlingStoreCall = false;
  bool _updateRefreshPending = false;

  /// The store has to be asked once more when the call in flight is over:
  /// an update arrived during it, or it left a payment unconfirmed.
  bool _refreshOwed = false;

  /// How many more times the store's server is asked about a payment that
  /// could not be confirmed. The store SDK's memory of the customer does
  /// not hold such a payment, so an ordinary read would not show it.
  int _confirmationsLeft = 0;

  /// Pro was on for the guest who signed in to this account, and the store
  /// has not answered for the account since: not yet, or not since the app
  /// was last started.
  bool _guestHadPro = false;
  bool _purchaseLeftWithGuest = false;

  /// False until the store is switched on for this build. Until then
  /// nothing can be bought, so every Pro feature is open to everyone.
  bool get storeEnabled => _gateway != null;

  SubscriptionState get state => _state;

  bool get isPremium => _state.isPremiumAt(_clock());

  /// Pro was on for a guest, the guest signed in, and the store has no Pro
  /// for the account. The store joins a guest's purchase to an account only
  /// when that account is new to it or was never joined with a guest
  /// before; otherwise the purchase stays with the store account until
  /// [restore] brings it over. Lasts until Pro arrives, a restore has
  /// looked, or the account changes; closing the app does not end it.
  bool get purchaseLeftWithGuest => _purchaseLeftWithGuest;

  /// The subscription status the rest of the app should work with, given
  /// what is [stored] in preferences.
  ///
  /// While the store is off there is nothing to buy, so Pro is open to
  /// everyone: features must not sit behind a payment nobody can make.
  /// With the store on, only the store grants Pro; a stored value is at most
  /// a copy of its last answer, so Pro from the free period does not carry
  /// over. Test purchases use RevenueCat Test Store.
  SubscriptionStatus statusFor(SubscriptionStatus stored) {
    if (!storeEnabled) return SubscriptionStatus.pro;
    if (isPremium) return SubscriptionStatus.pro;
    return SubscriptionStatus.free;
  }

  UserPreferences applyTo(UserPreferences preferences) {
    final status = statusFor(preferences.subscriptionStatus);
    return status == preferences.subscriptionStatus
        ? preferences
        : preferences.copyWith(subscriptionStatus: status);
  }

  /// Switches to the account that just became active: brings back what the
  /// store last confirmed for it, then reconnects in the background.
  Future<void> attach(AccountDataScope scope) async {
    final gateway = _gateway;
    if (gateway == null) return;
    final generation = ++_generation;
    final previous = _scope;
    final sameAccount = previous != null && previous.uid == scope.uid;
    final guestSignedIn =
        previous != null && previous.uid == null && scope.uid != null;
    if (!sameAccount) _guestHadPro = guestSignedIn && isPremium;
    _scope = scope;
    // An attempt still waiting belongs to the account that just left, and
    // so does a payment that was waiting to be confirmed.
    _cancelRefreshRetry();
    _confirmationsLeft = 0;
    _setState(
      SubscriptionState.none,
      leftWithGuest: sameAccount ? null : false,
    );
    // What is saved for a guest belongs to the anonymous customer of that
    // one guest session: signing in leaves that customer behind, and the
    // store makes a new one after a sign-out.
    if (guestSignedIn) {
      await _forget(previous);
    } else if (previous?.uid != null && scope.uid == null) {
      await _forget(scope);
    }
    if (!sameAccount) {
      // Leaving an account ends what was noted for it.
      if (previous?.uid != null) await _noteGuestPurchase(previous!, false);
      if (_guestHadPro) await _noteGuestPurchase(scope, true);
    }
    final saved = await _load(scope);
    // Noted before the app was last closed: the store's answer for the
    // account decides, as it does right after the sign-in.
    final noted = !sameAccount && await _guestPurchaseNoted(scope);
    if (generation != _generation || _disposed) return;
    if (noted) _guestHadPro = true;
    _setState(saved);
    // Needs the network, which a cold start must never wait for.
    unawaited(_enqueue(() => _connectAndRefresh(scope, generation)));
  }

  /// Asks the store again. Called when the app returns to the foreground,
  /// where a renewal, a cancellation or a refund may have happened since.
  Future<void> refresh() {
    final scope = _scope;
    if (_gateway == null || scope == null) return Future<void>.value();
    final generation = _generation;
    return _enqueue(() => _connectAndRefresh(scope, generation));
  }

  Future<List<SubscriptionPlan>> loadPlans() =>
      _forCurrentAccount((gateway) => gateway.plans());

  /// Buys [plan]. Completes normally only when the store has taken the
  /// purchase; Pro is then already on. After a failure of the kind
  /// [PurchaseFailureKind.unconfirmed], here or in [restore], the store's
  /// server is asked again in the background, a few times if the payment
  /// is slow to show up, and Pro turns on by itself.
  Future<void> purchase(SubscriptionPlan plan) => _forCurrentAccount(
    (gateway) => gateway.purchase(plan),
    accept: true,
  ).then((_) {});

  /// Returns whether an earlier purchase was found and Pro is now on.
  Future<bool> restore() async {
    final state = await _forCurrentAccount(
      (gateway) => gateway.restore(),
      accept: true,
    );
    final scope = _scope;
    if (!_disposed && scope != null) {
      // The store account has been looked at: what a guest bought is with
      // this account now, or is not there to bring over.
      _setState(_state, leftWithGuest: false);
      await _noteGuestPurchase(scope, false);
    }
    return state.isPremiumAt(_clock());
  }

  /// Shows the App Store sheet for an offer code. What the code starts is
  /// reported by the store afterwards, like any other change.
  Future<void> presentOfferCodeSheet() =>
      _forCurrentAccount((gateway) => gateway.presentOfferCodeSheet());

  PurchaseGateway _requireGateway() =>
      _gateway ??
      (throw const PurchaseFailure(
        PurchaseFailureKind.store,
        'purchases are not switched on in this build',
      ));

  Future<T> _forCurrentAccount<T>(
    Future<T> Function(PurchaseGateway gateway) action, {
    bool accept = false,
  }) async {
    final gateway = _requireGateway();
    final scope = _scope ?? AccountDataStore.current;
    _scope = scope;
    final generation = _generation;
    return _enqueue(() async {
      try {
        _checkAccount(scope, generation);
        await _connect(scope, generation, rethrowFailure: true);
        // An account may change while the native SDK is connecting.
        _checkAccount(scope, generation);
        _handlingStoreCall = true;
        try {
          final result = await action(gateway);
          _checkAccount(scope, generation);
          if (accept) await _accept(result as SubscriptionState);
          _checkAccount(scope, generation);
          return result;
        } on PurchaseFailure catch (failure) {
          // The store may have the payment. The caller gets the failure as
          // it is; the answer is fetched again behind it, for as long as
          // this is still the account that paid.
          if (failure.kind == PurchaseFailureKind.unconfirmed &&
              generation == _generation) {
            // An ordinary read that was waiting must not hold this one up.
            _cancelRefreshRetry();
            _confirmationsLeft = _refreshRetryDelays.length + 1;
            _refreshOwed = true;
          }
          rethrow;
        } finally {
          _handlingStoreCall = false;
        }
      } finally {
        _refreshIfOwed();
      }
    });
  }

  void _checkAccount(AccountDataScope scope, int generation) {
    if (_disposed || generation != _generation || !identical(scope, _scope)) {
      throw const PurchaseFailure(
        PurchaseFailureKind.cancelled,
        'the account changed before this operation completed',
      );
    }
  }

  /// [retry] counts the attempts already made after a failure.
  Future<void> _connectAndRefresh(
    AccountDataScope scope,
    int generation, {
    int retry = 0,
  }) async {
    try {
      await _connect(scope, generation);
      if (_disposed || generation != _generation) return;
      if (!identical(_connectedScope, scope)) {
        // Still on the previous customer, so its answer is not this account's.
        _retryRefreshLater(scope, generation, retry);
        return;
      }
      var answered = false;
      // A payment waiting to be confirmed needs the store's server. Other
      // reads in between stay ordinary while the next such attempt waits.
      final confirming = _confirmationsLeft > 0 && _refreshRetry == null;
      _handlingStoreCall = true;
      try {
        // This read covers whatever arrived before it.
        _refreshOwed = false;
        final gateway = _gateway!;
        final fresh = await (confirming
            ? gateway.confirmedState()
            : gateway.currentState());
        answered = true;
        if (generation == _generation) {
          if (confirming) _confirmationsLeft--;
          await _accept(fresh);
        }
      } on PurchaseFailure catch (failure) {
        _log('refresh skipped: $failure');
      } finally {
        _handlingStoreCall = false;
      }
      if (!answered) {
        _retryRefreshLater(scope, generation, retry);
      } else if (confirming && _confirmationsLeft > 0) {
        // Asked, and the payment is not there yet: it may need longer.
        _retryRefreshLater(
          scope,
          generation,
          _refreshRetryDelays.length - _confirmationsLeft,
        );
      }
    } finally {
      // Even without an answer time has passed, and a period may have ended.
      _notifyIfPremiumChanged();
      _refreshIfOwed();
    }
  }

  /// The store could not be asked, or has not confirmed a payment yet.
  /// Tries again after a while, a few times, for as long as [scope] stays
  /// the active account.
  void _retryRefreshLater(AccountDataScope scope, int generation, int retry) {
    if (_disposed || generation != _generation) return;
    _cancelRefreshRetry();
    if (retry >= _refreshRetryDelays.length) return;
    _refreshRetry = Timer(_refreshRetryDelays[retry], () {
      _refreshRetry = null;
      if (_disposed || generation != _generation) return;
      unawaited(
        _enqueue(() => _connectAndRefresh(scope, generation, retry: retry + 1)),
      );
    });
  }

  void _cancelRefreshRetry() {
    _refreshRetry?.cancel();
    _refreshRetry = null;
  }

  Future<void> _connect(
    AccountDataScope scope,
    int generation, {
    bool rethrowFailure = false,
  }) async {
    final gateway = _gateway!;
    if (_disposed ||
        generation != _generation ||
        identical(_connectedScope, scope)) {
      return;
    }
    _handlingStoreCall = true;
    try {
      if (_started) {
        await gateway.switchUser(scope.uid);
      } else {
        await gateway.start(scope.uid);
        _started = true;
        _updates = gateway.updates.listen(_onStoreUpdate);
      }
      _connectedScope = scope;
    } on PurchaseFailure catch (failure) {
      _log('connect failed: $failure');
      if (rethrowFailure) rethrow;
    } finally {
      _handlingStoreCall = false;
    }
  }

  void _onStoreUpdate(SubscriptionState update) {
    // Listener payloads have no reliable app-account identity. A delayed
    // event from the old customer only asks us to re-read the current one.
    // A re-read that is already on its way covers this event as well, and
    // reading can emit an event itself, so it never asks for another.
    if (_disposed || _updateRefreshPending) return;
    if (_handlingStoreCall) {
      // Explicit SDK calls consume their own result and may emit events too,
      // but a real change can arrive during one and must not be lost.
      _refreshOwed = true;
      return;
    }
    _refreshForUpdate();
  }

  void _refreshForUpdate() {
    if (_updateRefreshPending || !identical(_connectedScope, _scope)) return;
    _updateRefreshPending = true;
    unawaited(refresh().whenComplete(() => _updateRefreshPending = false));
  }

  /// Runs the one refresh owed for what happened during the last store call.
  void _refreshIfOwed() {
    if (!_refreshOwed) return;
    _refreshOwed = false;
    if (!_disposed) _refreshForUpdate();
  }

  Future<void> _accept(SubscriptionState next) async {
    final scope = _scope;
    if (_disposed || scope == null) return;
    final premium = next.isPremiumAt(_clock());
    if (premium) _confirmationsLeft = 0;
    // The store has answered for this account: nothing is left to retry,
    // unless a payment is still waiting to be confirmed.
    if (_confirmationsLeft == 0) _cancelRefreshRetry();
    // The account's first answer tells whether the store joined to it what
    // the guest had bought.
    final leftWithGuest = !premium && (_guestHadPro || _purchaseLeftWithGuest);
    _guestHadPro = false;
    _setState(next, leftWithGuest: leftWithGuest);
    try {
      final preferences = await scope.getPreferences();
      await preferences.setString(snapshotKey, jsonEncode(next.toJson()));
    } catch (error) {
      _log('could not save the confirmed state: $error');
    }
    // Pro is with the account: nothing is left with the store account.
    if (premium) await _noteGuestPurchase(scope, false);
  }

  /// [leftWithGuest] is the new [purchaseLeftWithGuest]; null keeps it.
  void _setState(SubscriptionState next, {bool? leftWithGuest}) {
    final hint = leftWithGuest ?? _purchaseLeftWithGuest;
    final changed = next != _state || hint != _purchaseLeftWithGuest;
    _state = next;
    _purchaseLeftWithGuest = hint;
    final premium = isPremium;
    if (changed || premium != _lastPremium) {
      _lastPremium = premium;
      notifyListeners();
    }
  }

  void _notifyIfPremiumChanged() {
    if (_disposed) return;
    final premium = isPremium;
    if (premium == _lastPremium) return;
    _lastPremium = premium;
    notifyListeners();
  }

  Future<SubscriptionState> _load(AccountDataScope scope) async {
    try {
      final preferences = await scope.getPreferences();
      final raw = preferences.getString(snapshotKey);
      if (raw == null) return SubscriptionState.none;
      return SubscriptionState.fromJson(jsonDecode(raw));
    } catch (_) {
      return SubscriptionState.none;
    }
  }

  Future<void> _forget(AccountDataScope scope) async {
    try {
      final preferences = await scope.getPreferences();
      if (preferences.containsKey(snapshotKey)) {
        await preferences.remove(snapshotKey);
      }
    } catch (error) {
      _log('could not remove the saved state: $error');
    }
  }

  /// Writes down for [scope], or strikes out, that what a guest bought may
  /// still be with the store account.
  Future<void> _noteGuestPurchase(AccountDataScope scope, bool left) async {
    try {
      final preferences = await scope.getPreferences();
      if (left) {
        await preferences.setBool(guestPurchaseKey, true);
      } else if (preferences.containsKey(guestPurchaseKey)) {
        await preferences.remove(guestPurchaseKey);
      }
    } catch (error) {
      _log('could not save the note about a guest purchase: $error');
    }
  }

  Future<bool> _guestPurchaseNoted(AccountDataScope scope) async {
    try {
      final preferences = await scope.getPreferences();
      return preferences.getBool(guestPurchaseKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Customer switches and all customer-bound store calls run one at a time.
  Future<T> _enqueue<T>(Future<T> Function() task) {
    final previous = _queue;
    final next = previous == null
        ? Future<T>.sync(task)
        : previous.then((_) => task());
    final tail = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    _queue = tail;
    unawaited(
      tail.then((_) {
        if (identical(_queue, tail)) _queue = null;
      }),
    );
    return next;
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[Subscription] $message');
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelRefreshRetry();
    unawaited(_updates?.cancel());
    super.dispose();
  }
}

SubscriptionController? _appSubscription;

/// The app-wide subscription state.
SubscriptionController get appSubscription =>
    _appSubscription ??= SubscriptionController.fromConfig();

@visibleForTesting
set appSubscription(SubscriptionController? controller) =>
    _appSubscription = controller;
