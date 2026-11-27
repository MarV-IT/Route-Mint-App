import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/core/subscription/purchase_gateway.dart';
import 'package:route_mint_app/core/subscription/subscription_controller.dart';
import 'package:route_mint_app/core/subscription/subscription_models.dart';

/// A store that answers from memory, one customer record per account.
class FakeGateway implements PurchaseGateway {
  final _updates = StreamController<SubscriptionState>.broadcast(sync: true);

  /// What the "store" knows about each customer; null is the anonymous one.
  final byUser = <String?, SubscriptionState>{};

  /// Every call in order, e.g. `start:A`, `switch:null`, `state`.
  final calls = <String>[];

  String? user;
  bool started = false;

  /// Whether the store joins what a guest bought to the account that signs
  /// in. RevenueCat does so for an account that is new to it or was never
  /// joined with a guest before, and for no other.
  bool joinsGuestToAccount = false;

  PurchaseFailure? connectFailure;
  PurchaseFailure? stateFailure;
  PurchaseFailure? plansFailure;
  PurchaseFailure? purchaseFailure;
  PurchaseFailure? restoreFailure;
  PurchaseFailure? offerCodeFailure;

  List<SubscriptionPlan> offered = const [annualPlan, monthlyPlan];

  /// What the store reports after a successful purchase or restore.
  SubscriptionState purchased = activeAnnual;
  SubscriptionState restored = SubscriptionState.none;

  /// Lets a test hold a purchase open, as the payment sheet does.
  Completer<void>? purchaseGate;
  Completer<void>? connectGate;
  Completer<void>? restoreGate;

  /// Holds a read open after the store has been asked.
  Completer<void>? stateGate;
  bool emitOnStateRead = false;

  /// What the store SDK last heard, once a test sets it. [currentState]
  /// then answers with this instead of asking the store, as the real SDK
  /// does while its cache is fresh. Anything the store itself answers or
  /// reports brings it up to date; an ordinary read does not.
  SubscriptionState? cached;

  SubscriptionState _heard(SubscriptionState state) {
    if (cached != null) cached = state;
    return state;
  }

  void pushStale(SubscriptionState state) => _updates.add(state);

  @override
  Stream<SubscriptionState> get updates => _updates.stream;

  /// A change the app did not ask for: a renewal, a refund.
  void push(SubscriptionState state) {
    byUser[user] = _heard(state);
    _updates.add(state);
  }

  @override
  Future<void> start(String? appUserId) async {
    calls.add('start:$appUserId');
    await connectGate?.future;
    if (connectFailure != null) throw connectFailure!;
    started = true;
    user = appUserId;
    _heard(byUser[user] ?? SubscriptionState.none);
  }

  @override
  Future<void> switchUser(String? appUserId) async {
    calls.add('switch:$appUserId');
    await connectGate?.future;
    if (connectFailure != null) throw connectFailure!;
    if ((user == null) != (appUserId == null)) {
      // Signing in leaves the anonymous customer behind for good, and
      // signing out makes a new one.
      final guest = byUser.remove(null);
      if (appUserId != null && guest != null && joinsGuestToAccount) {
        byUser[appUserId] = guest;
      }
    }
    user = appUserId;
    _heard(byUser[user] ?? SubscriptionState.none);
  }

  @override
  Future<SubscriptionState> currentState() async {
    calls.add('state');
    // The answer is what the store knew at the moment it was asked.
    final answer = cached ?? byUser[user] ?? SubscriptionState.none;
    final gate = stateGate;
    if (gate != null) await gate.future;
    if (stateFailure != null) throw stateFailure!;
    if (emitOnStateRead) _updates.add(answer);
    return answer;
  }

  /// Always asks the store. [stateGate] and [stateFailure] hold it open or
  /// fail it as they do [currentState].
  @override
  Future<SubscriptionState> confirmedState() async {
    calls.add('confirm');
    final answer = byUser[user] ?? SubscriptionState.none;
    final gate = stateGate;
    if (gate != null) await gate.future;
    if (stateFailure != null) throw stateFailure!;
    if (emitOnStateRead) _updates.add(answer);
    return _heard(answer);
  }

  @override
  Future<List<SubscriptionPlan>> plans() async {
    calls.add('plans');
    if (plansFailure != null) throw plansFailure!;
    return List.of(offered);
  }

  @override
  Future<SubscriptionState> purchase(SubscriptionPlan plan) async {
    calls.add('purchase:${plan.id}');
    await purchaseGate?.future;
    if (purchaseFailure != null) throw purchaseFailure!;
    return byUser[user] = _heard(purchased);
  }

  @override
  Future<SubscriptionState> restore() async {
    calls.add('restore');
    await restoreGate?.future;
    if (restoreFailure != null) throw restoreFailure!;
    return byUser[user] = _heard(restored);
  }

  @override
  Future<void> presentOfferCodeSheet() async {
    calls.add('offerCode');
    if (offerCodeFailure != null) throw offerCodeFailure!;
  }

  Future<void> close() => _updates.close();
}

/// The moment the fixtures below were "confirmed by the store".
final checkedAt = DateTime(2026, 11, 12, 10);

const annualPlan = SubscriptionPlan(
  id: r'$rc_annual',
  period: PlanPeriod.annual,
  priceText: r'$39.99',
  price: 39.99,
  currencyCode: 'USD',
  monthlyPriceText: r'$3.33',
  trial: FreeTrial(7, TrialUnit.day),
);

const monthlyPlan = SubscriptionPlan(
  id: r'$rc_monthly',
  period: PlanPeriod.monthly,
  priceText: r'$4.99',
  price: 4.99,
  currencyCode: 'USD',
);

/// Paid for a year from [checkedAt] and set to renew.
final activeAnnual = SubscriptionState(
  entitled: true,
  period: PlanPeriod.annual,
  expiresAt: DateTime(2027, 11, 12, 10),
  willRenew: true,
  store: SubscriptionStore.playStore,
  checkedAt: checkedAt,
);

SubscriptionState stateWith({
  bool entitled = true,
  PlanPeriod? period = PlanPeriod.monthly,
  DateTime? expiresAt,
  bool willRenew = true,
  bool inTrial = false,
  bool hasBillingIssue = false,
  SubscriptionStore store = SubscriptionStore.playStore,
  Uri? managementUrl,
  DateTime? checked,
}) => SubscriptionState(
  entitled: entitled,
  period: period,
  expiresAt: expiresAt,
  willRenew: willRenew,
  inTrial: inTrial,
  hasBillingIssue: hasBillingIssue,
  store: store,
  managementUrl: managementUrl,
  checkedAt: checked ?? checkedAt,
);

/// A build without store keys: nothing is sold and Pro is open to everyone.
/// Disposed when the test ends.
SubscriptionController subscriptionWithoutStore() {
  final controller = SubscriptionController();
  addTearDown(controller.dispose);
  return controller;
}

/// A build that sells Pro, with [gateway] standing in for the store. Both
/// are closed when the test ends.
SubscriptionController subscriptionWithStore([FakeGateway? gateway]) {
  final store = gateway ?? FakeGateway();
  final controller = SubscriptionController(
    gateway: store,
    clock: () => checkedAt,
    // A retry left waiting would outlive the widget tree of a test.
    refreshRetryDelays: const [],
  );
  addTearDown(() async {
    controller.dispose();
    await store.close();
  });
  return controller;
}

/// Makes [controller] the app-wide one until the test ends, for code that
/// reaches it without being handed one, such as the help texts.
SubscriptionController useAppSubscription(SubscriptionController controller) {
  appSubscription = controller;
  addTearDown(() => appSubscription = const UnchosenSubscription());
  return controller;
}

/// The app-wide controller of a test that has not said which build it is
/// about; flutter_test_config.dart puts it there before every test file.
/// The keys in SubscriptionConfig decide what a release sells and must not
/// decide what a test sees, so every use of this one fails the test.
class UnchosenSubscription implements SubscriptionController {
  const UnchosenSubscription();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(
    'This test reaches the app-wide subscription controller without saying '
    'whether the store is on. Hand the widget a controller, or first call '
    'useAppSubscription(subscriptionWithoutStore()) or '
    'useAppSubscription(subscriptionWithStore()).',
  );
}
