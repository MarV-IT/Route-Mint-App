import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/core/preferences/user_preferences.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/core/subscription/subscription_controller.dart';
import 'package:route_mint_app/core/subscription/entitlement_service.dart';
import 'package:route_mint_app/core/subscription/subscription_models.dart';
import 'package:route_mint_app/core/tax/tax_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

const _offline = PurchaseFailure(PurchaseFailureKind.network, 'offline');

/// Timers started inside [run], held back so a test decides when each one
/// goes off and can see which are still waiting.
class _HeldTimers {
  final waiting = <_HeldTimer>[];

  T run<T>(T Function() body) => runZoned(
    body,
    zoneSpecification: ZoneSpecification(
      createTimer: (self, parent, zone, duration, callback) {
        // Plain "next turn" timers are not what these tests are about.
        if (duration == Duration.zero) {
          return parent.createTimer(zone, duration, callback);
        }
        final timer = _HeldTimer(duration, callback, waiting);
        waiting.add(timer);
        return timer;
      },
    ),
  );
}

class _HeldTimer implements Timer {
  _HeldTimer(this.duration, this._callback, this._waiting);

  final Duration duration;
  final void Function() _callback;
  final List<_HeldTimer> _waiting;

  /// Goes off now, as it would once [duration] has passed.
  void fire() {
    _waiting.remove(this);
    _callback();
  }

  @override
  void cancel() => _waiting.remove(this);

  @override
  bool get isActive => _waiting.contains(this);

  @override
  int get tick => 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeGateway gateway;
  late DateTime now;
  late SubscriptionController controller;
  var notifications = 0;

  /// Retries are off unless a test is about them: a timer left waiting
  /// must not reach into the next test.
  SubscriptionController newController([
    FakeGateway? store,
    List<Duration> retryDelays = const [],
  ]) => SubscriptionController(
    gateway: store ?? gateway,
    clock: () => now,
    refreshRetryDelays: retryDelays,
  )..addListener(() => notifications++);

  int stateReads([FakeGateway? store]) =>
      (store ?? gateway).calls.where((call) => call == 'state').length;

  /// Reads that went to the store's server, past what the SDK remembers.
  int confirmReads() => gateway.calls.where((call) => call == 'confirm').length;

  /// Makes [uid] the app's active account, as signing in does.
  Future<AccountDataScope> account(String? uid) async {
    await AccountDataStore.activate(uid);
    return AccountDataStore.current;
  }

  /// Attaches and waits for the background store calls to finish.
  Future<void> attach(SubscriptionController target, String? uid) async {
    await target.attach(await account(uid));
    await pumpEventQueue();
  }

  Future<SubscriptionState> savedFor(String? uid) async {
    final preferences = await (await account(uid)).getPreferences();
    final raw = preferences.getString(SubscriptionController.snapshotKey);
    return raw == null
        ? SubscriptionState.none
        : SubscriptionState.fromJson(jsonDecode(raw));
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AccountDataStore.resetForTesting();
    gateway = FakeGateway();
    now = checkedAt;
    notifications = 0;
    controller = newController();
  });

  tearDown(() async {
    controller.dispose();
    await gateway.close();
    AccountDataStore.resetForTesting();
  });

  group('before payments are switched on', () {
    test('without a store, Pro is open to everyone whatever was saved', () {
      final off = SubscriptionController();
      addTearDown(off.dispose);

      expect(off.storeEnabled, isFalse);
      // Nothing was bought; the features are simply not locked yet.
      expect(off.isPremium, isFalse);
      for (final stored in SubscriptionStatus.values) {
        expect(off.statusFor(stored), SubscriptionStatus.pro);
      }
      expect(
        off.applyTo(UserPreferences.defaults()).subscriptionStatus,
        SubscriptionStatus.pro,
      );
    });

    test('buying is refused rather than silently doing nothing', () async {
      final off = SubscriptionController();
      addTearDown(off.dispose);
      await off.attach(await account('A'));

      await expectLater(off.loadPlans(), throwsA(isA<PurchaseFailure>()));
      await expectLater(off.restore(), throwsA(isA<PurchaseFailure>()));
    });
  });

  group('at launch', () {
    test('asks the store for the signed-in account and turns Pro on', () async {
      gateway.byUser['A'] = activeAnnual;

      await attach(controller, 'A');

      expect(gateway.calls, ['start:A', 'state']);
      expect(controller.isPremium, isTrue);
      expect(controller.state, activeAnnual);
      expect(notifications, greaterThan(0));
      expect(await savedFor('A'), activeAnnual);
    });

    test('a guest is an anonymous customer', () async {
      await attach(controller, null);
      expect(gateway.calls, ['start:null', 'state']);
      expect(controller.isPremium, isFalse);
    });

    test('Pro is back before the store answers, and offline', () async {
      gateway.byUser['A'] = activeAnnual;
      await attach(controller, 'A');

      // Next cold start with no connection at all.
      final offlineStore = FakeGateway()
        ..connectFailure = _offline
        ..stateFailure = _offline;
      final restarted = newController(offlineStore);
      addTearDown(restarted.dispose);
      addTearDown(offlineStore.close);

      await restarted.attach(await account('A'));
      // No waiting for the network: the saved answer is already in force.
      expect(restarted.isPremium, isTrue);
      await pumpEventQueue();
      expect(restarted.isPremium, isTrue);
      expect(restarted.state, activeAnnual);
    });

    test('the store saying "not active" replaces what was saved', () async {
      gateway.byUser['A'] = activeAnnual;
      await attach(controller, 'A');

      // Refunded since the last launch.
      final refunded = stateWith(
        entitled: false,
        expiresAt: now,
        willRenew: false,
      );
      final nextLaunchStore = FakeGateway()..byUser['A'] = refunded;
      final restarted = newController(nextLaunchStore);
      addTearDown(restarted.dispose);
      addTearDown(nextLaunchStore.close);
      await attach(restarted, 'A');

      expect(restarted.isPremium, isFalse);
      expect(await savedFor('A'), refunded);
    });
  });

  group('coming back to the app', () {
    test('picks up a cancellation without touching Pro', () async {
      gateway.byUser['A'] = activeAnnual;
      await attach(controller, 'A');
      notifications = 0;

      final cancelled = stateWith(
        period: PlanPeriod.annual,
        expiresAt: activeAnnual.expiresAt,
        willRenew: false,
        checked: now.add(const Duration(hours: 1)),
      );
      gateway.byUser['A'] = cancelled;
      await controller.refresh();

      expect(controller.isPremium, isTrue);
      expect(controller.state.willRenew, isFalse);
      // Profile must hear about it to change "renews" into "ends".
      expect(notifications, 1);
    });

    test('offline, Pro lasts the paid period and the renewal grace', () async {
      final end = now.add(const Duration(days: 10));
      gateway.byUser['A'] = stateWith(expiresAt: end);
      await attach(controller, 'A');
      gateway.stateFailure = _offline;

      now = end.subtract(const Duration(minutes: 1));
      await controller.refresh();
      expect(controller.isPremium, isTrue);

      now = end.add(const Duration(days: 2));
      await controller.refresh();
      expect(controller.isPremium, isTrue);

      notifications = 0;
      now = end.add(const Duration(days: 3, minutes: 1));
      await controller.refresh();
      expect(controller.isPremium, isFalse);
      // The app is told, so Pro features switch off without a restart.
      expect(notifications, 1);
    });

    test('offline, a cancelled subscription ends on its date', () async {
      final end = now.add(const Duration(days: 10));
      gateway.byUser['A'] = stateWith(expiresAt: end, willRenew: false);
      await attach(controller, 'A');
      gateway.stateFailure = _offline;

      now = end.add(const Duration(minutes: 1));
      await controller.refresh();
      expect(controller.isPremium, isFalse);
    });

    test('a renewal pushed by the store is taken and saved', () async {
      final end = now.add(const Duration(days: 30));
      gateway.byUser['A'] = stateWith(expiresAt: end);
      await attach(controller, 'A');

      final renewed = stateWith(
        expiresAt: end.add(const Duration(days: 30)),
        checked: end,
      );
      gateway.push(renewed);
      await pumpEventQueue();

      expect(controller.state, renewed);
      expect(await savedFor('A'), renewed);
    });
  });

  group('when the store cannot be asked', () {
    const delays = SubscriptionController.defaultRefreshRetryDelays;
    late _HeldTimers timers;

    setUp(() {
      timers = _HeldTimers();
      // Retries as the app has them.
      controller.dispose();
      controller = newController(gateway, delays);
    });

    /// Attaches and waits for the store calls; a retry stays held.
    Future<void> attachHeld(SubscriptionController target, String? uid) async {
      final scope = await account(uid);
      await timers.run(() => target.attach(scope));
      await pumpEventQueue();
    }

    /// Lets the waiting retry go off and waits for its store calls.
    Future<void> fireRetry() async {
      timers.waiting.single.fire();
      await pumpEventQueue();
    }

    List<Duration> waits() => [
      for (final timer in timers.waiting) timer.duration,
    ];

    test('asks again after 10, 30 and 90 seconds, then leaves it until the '
        'app is opened again', () async {
      gateway.stateFailure = _offline;
      await attachHeld(controller, 'A');
      expect(waits(), [const Duration(seconds: 10)]);

      await fireRetry();
      expect(waits(), [const Duration(seconds: 30)]);
      await fireRetry();
      expect(waits(), [const Duration(seconds: 90)]);
      await fireRetry();
      expect(waits(), isEmpty);
      expect(stateReads(), 4);

      // Coming back to the app starts over.
      await timers.run(controller.refresh);
      expect(waits(), [const Duration(seconds: 10)]);
    });

    test('stops as soon as the store answers', () async {
      gateway
        ..byUser['A'] = activeAnnual
        ..stateFailure = _offline;
      await attachHeld(controller, 'A');
      await fireRetry();
      expect(controller.isPremium, isFalse);
      expect(waits(), hasLength(1));

      // Back online.
      gateway.stateFailure = null;
      await fireRetry();

      expect(controller.isPremium, isTrue);
      expect(await savedFor('A'), activeAnnual);
      expect(waits(), isEmpty);
      expect(stateReads(), 3);
    });

    test('an answer that comes another way calls the retry off', () async {
      gateway.stateFailure = _offline;
      await attachHeld(controller, 'A');
      expect(waits(), hasLength(1));

      gateway.stateFailure = null;
      await timers.run(controller.refresh);
      expect(waits(), isEmpty);

      // The result of a purchase is the store's answer too.
      gateway.stateFailure = _offline;
      await timers.run(controller.refresh);
      expect(waits(), hasLength(1));
      await timers.run(() => controller.purchase(annualPlan));
      expect(waits(), isEmpty);
    });

    test('an offline start connects by itself once the store is in '
        'reach', () async {
      gateway
        ..byUser['A'] = activeAnnual
        ..connectFailure = _offline;
      await attachHeld(controller, 'A');
      expect(gateway.calls, ['start:A']);
      expect(waits(), [const Duration(seconds: 10)]);

      gateway.connectFailure = null;
      await fireRetry();

      expect(gateway.calls, ['start:A', 'start:A', 'state']);
      expect(controller.isPremium, isTrue);
      expect(waits(), isEmpty);
    });

    test('a retry does not follow the customer to another account', () async {
      gateway
        ..byUser['A'] = activeAnnual
        ..connectFailure = _offline;
      await attachHeld(controller, 'A');
      final forA = timers.waiting.single;

      // B signs in; the store has not answered for B yet.
      gateway
        ..connectFailure = null
        ..connectGate = Completer<void>();
      await attachHeld(controller, 'B');
      expect(forA.isActive, isFalse);
      expect(waits(), isEmpty);

      // Even one that had already gone off asks nothing for A.
      forA.fire();
      gateway.connectGate!.complete();
      await pumpEventQueue();
      expect(gateway.calls, ['start:A', 'start:B', 'state']);
      expect(gateway.user, 'B');
      expect(controller.isPremium, isFalse);
    });

    test('disposing leaves no timer waiting', () async {
      final store = FakeGateway()..stateFailure = _offline;
      addTearDown(store.close);
      final closing = newController(store, delays);
      await attachHeld(closing, 'A');
      final retry = timers.waiting.single;

      closing.dispose();
      expect(timers.waiting, isEmpty);

      // Even one that had already gone off asks nothing.
      retry.fire();
      await pumpEventQueue();
      expect(stateReads(store), 1);
    });

    test('a refresh that fails after disposal starts no timer', () async {
      final store = FakeGateway()
        ..stateFailure = _offline
        ..stateGate = Completer<void>();
      addTearDown(store.close);
      final closing = newController(store, delays);
      await attachHeld(closing, 'A');
      expect(store.calls.last, 'state');

      closing.dispose();
      store.stateGate!.complete();
      await pumpEventQueue();
      expect(timers.waiting, isEmpty);
    });

    test('waits as long as it is told to', () async {
      controller.dispose();
      controller = newController(gateway, const [Duration(seconds: 1)]);
      gateway.stateFailure = _offline;
      await attachHeld(controller, 'A');
      expect(waits(), [const Duration(seconds: 1)]);

      await fireRetry();
      expect(waits(), isEmpty);
      expect(stateReads(), 2);
    });

    test('a purchase the store could not confirm is looked up again the '
        'same way', () async {
      await attachHeld(controller, 'A');
      gateway
        ..purchaseFailure = const PurchaseFailure(
          PurchaseFailureKind.unconfirmed,
        )
        ..cached = SubscriptionState.none
        ..stateFailure = _offline;
      await expectLater(
        timers.run(() => controller.purchase(annualPlan)),
        throwsA(isA<PurchaseFailure>()),
      );
      await pumpEventQueue();
      expect(waits(), [const Duration(seconds: 10)]);

      // Confirmed in the meantime.
      gateway
        ..byUser['A'] = activeAnnual
        ..stateFailure = null;
      await fireRetry();
      expect(controller.isPremium, isTrue);
      expect(waits(), isEmpty);
      // Both looks went to the store's server.
      expect(confirmReads(), 2);
    });

    group('or has not confirmed a payment yet', () {
      const unconfirmed = PurchaseFailure(PurchaseFailureKind.unconfirmed);

      /// A purchase the store may have taken, while the store SDK still
      /// remembers the customer without Pro.
      Future<void> buyUnconfirmed() async {
        await attachHeld(controller, 'A');
        gateway
          ..cached = SubscriptionState.none
          ..purchaseFailure = unconfirmed;
        await expectLater(
          timers.run(() => controller.purchase(annualPlan)),
          throwsA(same(unconfirmed)),
        );
        await pumpEventQueue();
      }

      test('its server is asked again after 10, 30 and 90 seconds, then '
          'left alone', () async {
        await buyUnconfirmed();
        expect(confirmReads(), 1);
        expect(waits(), [const Duration(seconds: 10)]);

        await fireRetry();
        expect(waits(), [const Duration(seconds: 30)]);
        await fireRetry();
        expect(waits(), [const Duration(seconds: 90)]);
        await fireRetry();
        expect(waits(), isEmpty);
        expect(confirmReads(), 4);
        expect(controller.isPremium, isFalse);

        // From here on a return to the app is an ordinary look again.
        final reads = stateReads();
        await timers.run(controller.refresh);
        expect(stateReads(), reads + 1);
        expect(confirmReads(), 4);
        expect(waits(), isEmpty);
      });

      test('Pro turns on with the attempt that finds the payment', () async {
        await buyUnconfirmed();
        expect(controller.isPremium, isFalse);

        // The payment reaches the store's server a little later.
        gateway.byUser['A'] = activeAnnual;
        await fireRetry();

        expect(controller.isPremium, isTrue);
        expect(await savedFor('A'), activeAnnual);
        expect(confirmReads(), 2);
        expect(waits(), isEmpty);
      });

      test('coming back from the payment sheet does not use up an '
          'attempt', () async {
        await attachHeld(controller, 'A');
        gateway
          ..cached = SubscriptionState.none
          ..purchaseFailure = unconfirmed
          ..purchaseGate = Completer<void>();
        final rejected = expectLater(
          timers.run(() => controller.purchase(annualPlan)),
          throwsA(same(unconfirmed)),
        );
        await pumpEventQueue();

        // The app is in front again before the store has answered.
        final refreshed = timers.run(controller.refresh);
        gateway.purchaseGate!.complete();
        await rejected;
        await refreshed;
        await pumpEventQueue();

        expect(confirmReads(), 1);
        expect(waits(), [const Duration(seconds: 10)]);
      });

      test('a look in between is an ordinary one and leaves the next attempt '
          'waiting', () async {
        await buyUnconfirmed();
        final reads = stateReads();

        await timers.run(controller.refresh);

        expect(stateReads(), reads + 1);
        expect(confirmReads(), 1);
        expect(waits(), [const Duration(seconds: 10)]);
      });

      test('an attempt that cannot reach the store is not counted', () async {
        await buyUnconfirmed();
        gateway.stateFailure = _offline;
        await fireRetry();
        expect(waits(), [const Duration(seconds: 30)]);

        gateway
          ..stateFailure = null
          ..byUser['A'] = activeAnnual;
        await fireRetry();
        expect(controller.isPremium, isTrue);
        expect(confirmReads(), 3);
        expect(waits(), isEmpty);
      });

      test('a read that reports an update of its own starts no loop', () async {
        gateway.emitOnStateRead = true;
        await buyUnconfirmed();
        final reads = stateReads();

        await fireRetry();

        expect(confirmReads(), 2);
        // The update is read once, from what the SDK now remembers.
        expect(stateReads(), reads + 1);
        expect(waits(), [const Duration(seconds: 30)]);
      });

      test('an ordinary retry that was waiting does not hold the first look '
          'up', () async {
        gateway.stateFailure = _offline;
        await attachHeld(controller, 'A');
        expect(waits(), [const Duration(seconds: 10)]);

        // Back in reach; the payment is taken but not confirmed.
        gateway
          ..stateFailure = null
          ..byUser['A'] = activeAnnual
          ..cached = SubscriptionState.none
          ..purchaseFailure = unconfirmed;
        await expectLater(
          timers.run(() => controller.purchase(annualPlan)),
          throwsA(same(unconfirmed)),
        );
        await pumpEventQueue();

        expect(controller.isPremium, isTrue);
        expect(confirmReads(), 1);
        expect(waits(), isEmpty);
      });

      test('the next account is asked nothing about it', () async {
        await buyUnconfirmed();
        final forA = timers.waiting.single;

        await attachHeld(controller, 'B');

        expect(forA.isActive, isFalse);
        expect(waits(), isEmpty);
        expect(gateway.calls.skipWhile((call) => call != 'switch:B'), [
          'switch:B',
          'state',
        ]);
      });
    });
  });

  group('a store update in the middle of a store call', () {
    test('is read once the call is over, and only once', () async {
      await attach(controller, 'A');
      gateway
        ..purchaseGate = Completer<void>()
        ..purchaseFailure = const PurchaseFailure(
          PurchaseFailureKind.cancelled,
        );
      final rejected = expectLater(
        controller.purchase(annualPlan),
        throwsA(isA<PurchaseFailure>()),
      );
      await pumpEventQueue();
      final reads = stateReads();

      // Bought on another device while the payment sheet is open here.
      gateway
        ..push(activeAnnual)
        ..push(activeAnnual);
      await pumpEventQueue();
      expect(stateReads(), reads, reason: 'one store call at a time');
      expect(controller.isPremium, isFalse);

      // The sheet is closed without buying. Reading the store reports an
      // update of its own, which must not start another read.
      gateway.emitOnStateRead = true;
      gateway.purchaseGate!.complete();
      await rejected;
      await pumpEventQueue();

      expect(controller.isPremium, isTrue);
      expect(await savedFor('A'), activeAnnual);
      expect(stateReads(), reads + 1);
    });

    test('is read again when it arrives while the store is being '
        'asked', () async {
      await attach(controller, 'A');
      gateway.stateGate = Completer<void>();
      final refresh = controller.refresh();
      await pumpEventQueue();
      final reads = stateReads();

      // The answer on its way is already out of date.
      gateway
        ..push(activeAnnual)
        ..emitOnStateRead = true;
      gateway.stateGate!.complete();
      await refresh;
      await pumpEventQueue();

      expect(controller.isPremium, isTrue);
      expect(stateReads(), reads + 1, reason: 'one more read and no loop');
    });

    test('is not carried over to the account that signs in next', () async {
      await attach(controller, 'A');
      gateway.purchaseGate = Completer<void>();
      final rejected = expectLater(
        controller.purchase(annualPlan),
        throwsA(isA<PurchaseFailure>()),
      );
      await pumpEventQueue();
      gateway.pushStale(activeAnnual);

      await controller.attach(await account('B'));
      gateway.purchaseGate!.complete();
      await rejected;
      await pumpEventQueue();

      expect(gateway.user, 'B');
      expect(controller.isPremium, isFalse);
      expect((await savedFor('B')).entitled, isFalse);
      // B is read once, for itself: the update went with A.
      expect(gateway.calls.skipWhile((call) => call != 'switch:B'), [
        'switch:B',
        'state',
      ]);
    });
  });

  group('switching accounts', () {
    test('a queued purchase cannot move to the next account', () async {
      gateway.connectGate = Completer<void>();
      await controller.attach(await account('A'));
      final purchase = controller.purchase(annualPlan);
      final rejected = expectLater(
        purchase,
        throwsA(
          isA<PurchaseFailure>().having(
            (f) => f.kind,
            'kind',
            PurchaseFailureKind.cancelled,
          ),
        ),
      );
      await controller.attach(await account('B'));
      gateway.connectGate!.complete();
      await rejected;
      await pumpEventQueue();
      expect(
        gateway.calls.where((call) => call.startsWith('purchase:')),
        isEmpty,
      );
      expect(gateway.user, 'B');
      expect(controller.isPremium, isFalse);
    });

    for (final restoring in [false, true]) {
      test(
        '${restoring ? 'restore' : 'purchase'} stays with its initiating account',
        () async {
          await attach(controller, 'A');
          final gate = Completer<void>();
          if (restoring) {
            gateway.restoreGate = gate;
            gateway.restored = activeAnnual;
          } else {
            gateway.purchaseGate = gate;
          }
          final operation = restoring
              ? controller.restore()
              : controller.purchase(annualPlan);
          final rejected = expectLater(
            operation,
            throwsA(
              isA<PurchaseFailure>().having(
                (f) => f.kind,
                'kind',
                PurchaseFailureKind.cancelled,
              ),
            ),
          );
          await pumpEventQueue();
          await controller.attach(await account('B'));
          await pumpEventQueue();
          expect(
            gateway.user,
            'A',
            reason: 'native account cannot change during payment',
          );
          expect(controller.isPremium, isFalse);
          gate.complete();
          await rejected;
          await pumpEventQueue();
          expect(gateway.byUser['A'], activeAnnual);
          expect(gateway.user, 'B');
          expect(controller.isPremium, isFalse);
          expect((await savedFor('B')).entitled, isFalse);
          await attach(controller, 'A');
          expect(controller.isPremium, isTrue);
        },
      );
    }

    test(
      'a delayed old-customer event never grants Pro to the new customer',
      () async {
        gateway.byUser['A'] = activeAnnual;
        await attach(controller, 'A');
        await attach(controller, 'B');
        gateway.emitOnStateRead = true;
        final reads = gateway.calls.where((call) => call == 'state').length;
        gateway.pushStale(activeAnnual);
        await pumpEventQueue();
        expect(controller.isPremium, isFalse);
        expect((await savedFor('B')).entitled, isFalse);
        expect(
          gateway.calls.where((call) => call == 'state').length,
          reads + 1,
          reason: 'SDK update callbacks must not cause a refresh loop',
        );
      },
    );

    test(
      'each account has its own Pro, on the device and in the store',
      () async {
        gateway.byUser['A'] = activeAnnual;
        await attach(controller, 'A');
        expect(controller.isPremium, isTrue);

        await attach(controller, 'B');
        expect(gateway.calls, containsAllInOrder(['switch:B', 'state']));
        expect(controller.isPremium, isFalse);
        // A's confirmed Pro is untouched and returns with A.
        expect(await savedFor('A'), activeAnnual);

        await controller.attach(await account('A'));
        expect(controller.isPremium, isTrue);
      },
    );

    test('signing out goes back to an anonymous customer', () async {
      gateway.byUser['A'] = activeAnnual;
      await attach(controller, 'A');
      await attach(controller, null);

      expect(gateway.calls, contains('switch:null'));
      expect(controller.isPremium, isFalse);
    });

    test('an account never inherits the previous customer while the switch '
        'cannot reach the store', () async {
      gateway.byUser['A'] = activeAnnual;
      await attach(controller, 'A');

      gateway.connectFailure = _offline;
      await attach(controller, 'B');

      // The store SDK is still on A; its answer must not be B's.
      expect(controller.isPremium, isFalse);
      expect((await savedFor('B')).entitled, isFalse);

      // A push for the old customer is ignored too.
      gateway.push(activeAnnual);
      await pumpEventQueue();
      expect(controller.isPremium, isFalse);

      // Back online, the switch is retried and B gets B's own answer.
      gateway
        ..connectFailure = null
        ..byUser['B'] = SubscriptionState.none;
      await controller.refresh();
      expect(gateway.user, 'B');
      expect(controller.isPremium, isFalse);
    });

    test('a slow answer for the previous account is dropped', () async {
      gateway.byUser['A'] = activeAnnual;
      // Attach A and, without waiting for the store, move on to B.
      await controller.attach(await account('A'));
      await controller.attach(await account('B'));
      await pumpEventQueue();

      expect(gateway.user, 'B');
      expect(controller.isPremium, isFalse);
      expect((await savedFor('B')).entitled, isFalse);
    });
  });

  group('a guest who bought Pro and then signs in', () {
    /// Buys as a guest, which is an anonymous customer of the store.
    Future<void> buyAsGuest() async {
      await attach(controller, null);
      await controller.purchase(annualPlan);
      expect(controller.isPremium, isTrue);
      expect(controller.purchaseLeftWithGuest, isFalse);
    }

    test(
      'keeps Pro when the store joins the purchase to the account',
      () async {
        await buyAsGuest();
        gateway.joinsGuestToAccount = true;

        await attach(controller, 'A');

        expect(controller.isPremium, isTrue);
        expect(controller.purchaseLeftWithGuest, isFalse);
      },
    );

    test('once the store has joined the purchase to the account, Pro that '
        'ends later is not taken for a purchase left behind', () async {
      await buyAsGuest();
      gateway.joinsGuestToAccount = true;
      await attach(controller, 'A');
      expect(controller.isPremium, isTrue);

      gateway.push(
        stateWith(entitled: false, expiresAt: now, willRenew: false),
      );
      await pumpEventQueue();

      expect(controller.isPremium, isFalse);
      expect(controller.purchaseLeftWithGuest, isFalse);
    });

    test('is pointed to Restore purchase when the store keeps the purchase '
        'apart from the account, and a restore brings it over', () async {
      await buyAsGuest();
      notifications = 0;

      // An account that was signed in before: the store joins nothing to it.
      await attach(controller, 'A');

      expect(controller.isPremium, isFalse);
      expect(controller.purchaseLeftWithGuest, isTrue);
      expect(notifications, greaterThan(0));
      // An ordinary look at the store changes nothing about that.
      await controller.refresh();
      expect(controller.purchaseLeftWithGuest, isTrue);

      gateway.restored = activeAnnual;
      expect(await controller.restore(), isTrue);
      expect(controller.isPremium, isTrue);
      expect(controller.purchaseLeftWithGuest, isFalse);
    });

    test('is told only once the store has answered for the account', () async {
      await buyAsGuest();
      gateway.stateFailure = _offline;
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isFalse);

      gateway.stateFailure = null;
      notifications = 0;
      await controller.refresh();
      expect(controller.purchaseLeftWithGuest, isTrue);
      // The store's answer is the same "no Pro" as before it was asked,
      // so this is the only thing the Pro screen hears of.
      expect(notifications, 1);
    });

    test('a restore that finds nothing ends the pointer', () async {
      await buyAsGuest();
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isTrue);
      notifications = 0;

      expect(await controller.restore(), isFalse);
      expect(controller.purchaseLeftWithGuest, isFalse);
      expect(notifications, 1);
    });

    test('the pointer does not follow to another account or back to a '
        'guest', () async {
      await buyAsGuest();
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isTrue);

      await attach(controller, 'B');
      expect(controller.purchaseLeftWithGuest, isFalse);

      await attach(controller, null);
      expect(controller.purchaseLeftWithGuest, isFalse);
    });

    test('activating the same account once more keeps the pointer, before '
        'and after the store has answered', () async {
      await buyAsGuest();
      gateway.stateFailure = _offline;
      await attach(controller, 'A');
      // The session is set up again, as after a start that failed.
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isFalse);

      gateway.stateFailure = null;
      await controller.refresh();
      expect(controller.purchaseLeftWithGuest, isTrue);

      // And once more, with nothing new from the store to go by.
      gateway.stateFailure = _offline;
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isTrue);
    });

    test('the pointer is back after the app was closed, and a restore ends '
        'it for later launches too', () async {
      await buyAsGuest();
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isTrue);

      // Next launch, signed in to the same account.
      final restarted = newController();
      addTearDown(restarted.dispose);
      await restarted.attach(await account('A'));
      // The store's answer for the account decides, as after the sign-in.
      expect(restarted.purchaseLeftWithGuest, isFalse);
      await pumpEventQueue();
      expect(restarted.isPremium, isFalse);
      expect(restarted.purchaseLeftWithGuest, isTrue);

      expect(await restarted.restore(), isFalse);
      expect(restarted.purchaseLeftWithGuest, isFalse);
      final later = newController();
      addTearDown(later.dispose);
      await attach(later, 'A');
      expect(later.purchaseLeftWithGuest, isFalse);
    });

    test('an app closed before the store has answered for the account '
        'still shows the pointer at the next launch', () async {
      await buyAsGuest();
      gateway.stateFailure = _offline;
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isFalse);

      gateway.stateFailure = null;
      final restarted = newController();
      addTearDown(restarted.dispose);
      await attach(restarted, 'A');
      expect(restarted.purchaseLeftWithGuest, isTrue);
    });

    test('once Pro has arrived for the account, a later launch without Pro '
        'shows no pointer', () async {
      await buyAsGuest();
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isTrue);
      gateway.byUser['A'] = activeAnnual;
      await controller.refresh();
      expect(controller.isPremium, isTrue);

      // That subscription has ended by the next launch.
      final nextLaunchStore = FakeGateway();
      final restarted = newController(nextLaunchStore);
      addTearDown(restarted.dispose);
      addTearDown(nextLaunchStore.close);
      await attach(restarted, 'A');

      expect(restarted.isPremium, isFalse);
      expect(restarted.purchaseLeftWithGuest, isFalse);
    });

    test(
      'an account that was left shows no pointer at a later launch',
      () async {
        await buyAsGuest();
        await attach(controller, 'A');
        expect(controller.purchaseLeftWithGuest, isTrue);
        await attach(controller, 'B');

        final restarted = newController();
        addTearDown(restarted.dispose);
        await attach(restarted, 'A');
        expect(restarted.purchaseLeftWithGuest, isFalse);
      },
    );

    test('what is noted for the pointer is account data: removed with the '
        'account', () async {
      expect(
        accountDataKeys,
        contains(SubscriptionController.guestPurchaseKey),
      );
      await buyAsGuest();
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isTrue);
      await (await account('A')).clear();

      final restarted = newController();
      addTearDown(restarted.dispose);
      await attach(restarted, 'A');
      expect(restarted.purchaseLeftWithGuest, isFalse);
    });

    test('a guest without Pro, or an account that follows another account, '
        'is told nothing', () async {
      await attach(controller, null);
      await attach(controller, 'A');
      expect(controller.purchaseLeftWithGuest, isFalse);

      gateway.byUser['A'] = activeAnnual;
      await controller.refresh();
      expect(controller.isPremium, isTrue);
      await attach(controller, 'B');
      expect(controller.isPremium, isFalse);
      expect(controller.purchaseLeftWithGuest, isFalse);
    });

    test('nothing saved for the guest is left for the next guest', () async {
      await buyAsGuest();
      expect((await savedFor(null)).entitled, isTrue);

      // The store joins the purchase to the new account, and the anonymous
      // customer is gone with it.
      gateway.joinsGuestToAccount = true;
      await attach(controller, 'A');
      expect(controller.isPremium, isTrue);
      expect((await savedFor(null)).entitled, isFalse);

      // Signed out again, before the store has answered for the new
      // anonymous customer: nothing is known, so nothing is unlocked.
      gateway.connectGate = Completer<void>();
      await controller.attach(await account(null));
      expect(controller.isPremium, isFalse);

      gateway.connectGate!.complete();
      await pumpEventQueue();
      expect(controller.isPremium, isFalse);
      // The account keeps what the store confirmed for it.
      expect(await savedFor('A'), activeAnnual);
    });

    test('a sign-out never brings back what an earlier guest had '
        'saved', () async {
      // Left on the device by an earlier guest session.
      final guest = await (await account(null)).getPreferences();
      await guest.setString(
        SubscriptionController.snapshotKey,
        jsonEncode(activeAnnual.toJson()),
      );
      await attach(controller, 'A');

      gateway.connectGate = Completer<void>();
      await controller.attach(await account(null));
      expect(controller.isPremium, isFalse);
      expect((await savedFor(null)).entitled, isFalse);
      gateway.connectGate!.complete();
      await pumpEventQueue();
    });
  });

  group('buying', () {
    test('Pro is on as soon as the store takes the purchase', () async {
      await attach(controller, 'A');
      expect(controller.isPremium, isFalse);
      notifications = 0;

      final plans = await controller.loadPlans();
      await controller.purchase(plans.first);

      expect(gateway.calls.last, r'purchase:$rc_annual');
      expect(controller.isPremium, isTrue);
      expect(notifications, 1);
      expect(await savedFor('A'), activeAnnual);
    });

    test('a cancelled or failed purchase changes nothing', () async {
      await attach(controller, 'A');
      notifications = 0;
      for (final kind in [
        PurchaseFailureKind.cancelled,
        PurchaseFailureKind.pending,
        PurchaseFailureKind.store,
      ]) {
        gateway.purchaseFailure = PurchaseFailure(kind);
        await expectLater(
          controller.purchase(annualPlan),
          throwsA(isA<PurchaseFailure>().having((f) => f.kind, 'kind', kind)),
        );
      }
      expect(controller.isPremium, isFalse);
      expect(notifications, 0);
    });

    test(
      'a pending purchase turns Pro on when the store approves it',
      () async {
        await attach(controller, 'A');
        gateway.purchaseFailure = const PurchaseFailure(
          PurchaseFailureKind.pending,
        );
        await expectLater(
          controller.purchase(annualPlan),
          throwsA(isA<PurchaseFailure>()),
        );

        gateway.push(activeAnnual);
        await pumpEventQueue();
        expect(controller.isPremium, isTrue);
      },
    );

    test('plans can be loaded after an offline start', () async {
      gateway.connectFailure = _offline;
      await attach(controller, 'A');
      await expectLater(
        controller.loadPlans(),
        throwsA(
          isA<PurchaseFailure>().having(
            (f) => f.kind,
            'kind',
            PurchaseFailureKind.network,
          ),
        ),
      );

      gateway.connectFailure = null;
      expect(await controller.loadPlans(), hasLength(2));
      expect(gateway.user, 'A');
    });
  });

  group('restoring', () {
    test('finds an earlier purchase on a new phone', () async {
      await attach(controller, 'A');
      gateway.restored = activeAnnual;

      expect(await controller.restore(), isTrue);
      expect(controller.isPremium, isTrue);
      expect(await savedFor('A'), activeAnnual);
    });

    test('says so when there is nothing to restore', () async {
      await attach(controller, 'A');
      expect(await controller.restore(), isFalse);
      expect(controller.isPremium, isFalse);
    });
  });

  group('a payment the store could not confirm', () {
    const unconfirmed = PurchaseFailure(PurchaseFailureKind.unconfirmed);

    for (final restoring in [false, true]) {
      test('${restoring ? 'restore' : 'purchase'}: the caller hears of it at '
          'once and Pro turns on by itself', () async {
        await attach(controller, 'A');
        if (restoring) {
          gateway.restoreFailure = unconfirmed;
        } else {
          gateway.purchaseFailure = unconfirmed;
        }
        // The store has the payment; only confirming it failed, and the
        // store SDK still remembers the customer without Pro.
        gateway
          ..byUser['A'] = activeAnnual
          ..cached = SubscriptionState.none
          ..stateGate = Completer<void>();
        final reads = stateReads();

        // The failure arrives unchanged while the store is still being asked.
        await expectLater(
          restoring ? controller.restore() : controller.purchase(annualPlan),
          throwsA(same(unconfirmed)),
        );
        await pumpEventQueue();
        expect(confirmReads(), 1);
        expect(controller.isPremium, isFalse);

        gateway.stateGate!.complete();
        await pumpEventQueue();
        expect(controller.isPremium, isTrue);
        expect(await savedFor('A'), activeAnnual);
        // Asked once, and not from what the SDK remembered.
        expect(confirmReads(), 1);
        expect(stateReads(), reads);
      });
    }

    test('an ordinary look would not have found it', () async {
      await attach(controller, 'A');
      gateway
        ..byUser['A'] = activeAnnual
        ..cached = SubscriptionState.none;

      // Coming back to the app reads what the store SDK remembers.
      await controller.refresh();
      expect(controller.isPremium, isFalse);

      gateway.purchaseFailure = unconfirmed;
      await expectLater(
        controller.purchase(annualPlan),
        throwsA(same(unconfirmed)),
      );
      await pumpEventQueue();
      expect(controller.isPremium, isTrue);
    });

    test('no other failure asks the store again', () async {
      await attach(controller, 'A');
      final reads = stateReads();
      for (final kind in PurchaseFailureKind.values) {
        if (kind == PurchaseFailureKind.unconfirmed) continue;
        gateway
          ..purchaseFailure = PurchaseFailure(kind)
          ..restoreFailure = PurchaseFailure(kind);
        await expectLater(
          controller.purchase(annualPlan),
          throwsA(isA<PurchaseFailure>()),
        );
        await expectLater(
          controller.restore(),
          throwsA(isA<PurchaseFailure>()),
        );
      }
      await pumpEventQueue();
      expect(stateReads(), reads);
      expect(confirmReads(), 0);
    });

    test('is not looked up for the account that signs in next', () async {
      await attach(controller, 'A');
      gateway
        ..purchaseFailure = unconfirmed
        ..purchaseGate = Completer<void>();
      final rejected = expectLater(
        controller.purchase(annualPlan),
        throwsA(isA<PurchaseFailure>()),
      );
      await pumpEventQueue();

      await controller.attach(await account('B'));
      gateway.purchaseGate!.complete();
      await rejected;
      await pumpEventQueue();

      expect(gateway.calls.skipWhile((call) => call != 'switch:B'), [
        'switch:B',
        'state',
      ]);
      expect(controller.isPremium, isFalse);
    });
  });

  group('what the rest of the app sees', () {
    test('only the store grants Pro once payments are on', () async {
      await attach(controller, 'A');
      // A value carried in by a backup, or left from before the launch.
      expect(
        controller.statusFor(SubscriptionStatus.pro),
        SubscriptionStatus.free,
      );
      expect(
        controller.statusFor(SubscriptionStatus.free),
        SubscriptionStatus.free,
      );

      gateway.byUser['A'] = activeAnnual;
      await controller.refresh();
      for (final stored in SubscriptionStatus.values) {
        expect(controller.statusFor(stored), SubscriptionStatus.pro);
      }
    });

    test(
      'legacy tester access is free until the store confirms a purchase',
      () async {
        await attach(controller, 'A');
        final legacy = UserPreferences.fromJson({
          ...UserPreferences.fromCountry(Country.canada).toJson(),
          'subscriptionStatus': 'testerPro',
          'driverName': 'Original owner',
        });
        expect(legacy.subscriptionStatus, SubscriptionStatus.free);
        expect(legacy.toJson()['subscriptionStatus'], 'free');
        expect(legacy.driverName, 'Original owner');
        expect(legacy.country, Country.canada);
        expect(EntitlementService(legacy).isPro, isFalse);
        expect(EntitlementService(controller.applyTo(legacy)).isPro, isFalse);
        // A build without a store opens Pro to everyone. That is the rule for
        // such a build, not the old tester value coming back: the saved
        // status above is still free.
        final unconfigured = SubscriptionController();
        addTearDown(unconfigured.dispose);
        expect(EntitlementService(unconfigured.applyTo(legacy)).isPro, isTrue);

        gateway.byUser['A'] = activeAnnual;
        await controller.refresh();
        expect(EntitlementService(controller.applyTo(legacy)).isPro, isTrue);
      },
    );

    test(
      'preferences are rewritten only when the status really differs',
      () async {
        await attach(controller, 'A');
        final free = UserPreferences.fromCountry(Country.usa);
        expect(identical(controller.applyTo(free), free), isTrue);

        final stale = free.copyWith(subscriptionStatus: SubscriptionStatus.pro);
        final corrected = controller.applyTo(stale);
        expect(corrected.subscriptionStatus, SubscriptionStatus.free);
        // Nothing else about the user's settings is touched.
        expect(
          corrected.toJson()..remove('subscriptionStatus'),
          stale.toJson()..remove('subscriptionStatus'),
        );
      },
    );
  });

  test('the confirmed state is account data: removed with the account, '
      'never part of preferences', () async {
    expect(accountDataKeys, contains(SubscriptionController.snapshotKey));

    gateway.byUser['A'] = activeAnnual;
    await attach(controller, 'A');
    final scope = await account('A');
    await scope.clear();
    expect((await savedFor('A')).entitled, isFalse);

    // Preferences travel in backups; they must not carry the paid-through
    // date or anything else from the store.
    final preferencesJson = jsonEncode(
      UserPreferences.fromCountry(Country.usa).toJson(),
    );
    expect(preferencesJson, isNot(contains('expiresAt')));
    expect(preferencesJson, isNot(contains('entitled')));
  });

  group('offer codes', () {
    test('the App Store sheet is opened for the signed-in customer', () async {
      await attach(controller, 'A');
      await controller.presentOfferCodeSheet();
      expect(gateway.user, 'A');
      expect(gateway.calls.last, 'offerCode');
    });

    test(
      'a subscription started by a code turns Pro on when it arrives',
      () async {
        await attach(controller, 'A');
        await controller.presentOfferCodeSheet();
        expect(controller.isPremium, isFalse);

        gateway.push(activeAnnual);
        await pumpEventQueue();
        expect(controller.isPremium, isTrue);
      },
    );

    test('a store failure reaches the caller', () async {
      await attach(controller, 'A');
      gateway.offerCodeFailure = _offline;
      await expectLater(
        controller.presentOfferCodeSheet(),
        throwsA(isA<PurchaseFailure>()),
      );
    });

    test('is refused while payments are switched off', () async {
      final off = SubscriptionController();
      addTearDown(off.dispose);
      await expectLater(
        off.presentOfferCodeSheet(),
        throwsA(isA<PurchaseFailure>()),
      );
    });
  });
}
