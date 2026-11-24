import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/auth/account_session_service.dart';
import 'package:route_mint_app/core/backup/cloud_backup_service.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/location/geolocator_tracking_provider.dart';
import 'package:route_mint_app/core/location/trip_recovery_store.dart';
import 'package:route_mint_app/core/preferences/preferences_service.dart';
import 'package:route_mint_app/core/preferences/user_preferences.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/core/subscription/subscription_controller.dart';
import 'package:route_mint_app/core/tax/tax_service.dart';
import 'package:route_mint_app/features/onboarding/onboarding_screen.dart';
import 'package:route_mint_app/features/today/auto_detection_card.dart';
import 'package:route_mint_app/features/today/today_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../subscription/fakes.dart';

class _FakeGeolocator extends GeolocatorPlatform {
  final positions = StreamController<Position>.broadcast();

  /// Set to keep the first position of a start waiting, as a cold GPS does.
  Completer<Position>? fix;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) =>
      positions.stream;

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) =>
      fix?.future ?? Future.error(const LocationServiceDisabledException());
}

class _User extends Fake implements User {
  _User(this.uid);
  @override
  final String uid;
}

class _Auth extends Fake implements FirebaseAuth {
  final controller = StreamController<User?>.broadcast(sync: true);
  User? _user;
  @override
  User? get currentUser => _user;
  @override
  Stream<User?> authStateChanges() => controller.stream;
  void emit(String uid) {
    _user = _User(uid);
    controller.add(_user);
  }
}

class _SignedOut extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

/// Stands in for the app shell: holds the preferences and rebuilds Home when
/// a screen writes them, and shows a widget beside Home that follows the
/// detection state, as the tracking banner does. A write or a stop made
/// while building is an error here too.
class _Root extends StatefulWidget {
  const _Root({
    required this.initial,
    required this.strings,
    required this.writes,
  });

  final UserPreferences initial;
  final AppStrings strings;
  final List<UserPreferences> writes;

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  late UserPreferences preferences = widget.initial;

  /// A change that comes from the store, not from a screen.
  void setStatus(SubscriptionStatus status) => setState(
    () => preferences = preferences.copyWith(subscriptionStatus: status),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Column(
        children: [
          Expanded(
            child: TodayScreen(
              strings: widget.strings,
              unit: preferences.unit,
              preferences: preferences,
              onPreferencesChanged: (changed) {
                widget.writes.add(changed);
                setState(() => preferences = changed);
              },
              onPreferencesRefresh: () async {},
              onStartTrip: () {},
              onAddManually: () {},
              onAddExpense: () {},
              onReviewTrips: () {},
              onCheckPermissions: () async {},
              onOpenFuelLog: () {},
              cloudBackupService: CloudBackupService(auth: _SignedOut()),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: appAutoDetectionService.stateNotifier,
            builder: (context, state, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    ),
  );
}

void main() {
  final en = AppStrings(AppLanguage.english);
  final free = UserPreferences.fromCountry(Country.canada).copyWith(
    onboardingCompleted: true,
    featureGuideCompleted: true,
    autoTripDetectionEnabled: true,
  );
  final pro = free.copyWith(subscriptionStatus: SubscriptionStatus.pro);
  // The store's answer once a subscription is over.
  final lapsed = stateWith(
    entitled: false,
    expiresAt: checkedAt,
    willRenew: false,
  );

  late GeolocatorPlatform originalPlatform;
  late _FakeGeolocator geolocator;

  setUp(() {
    originalPlatform = GeolocatorPlatform.instance;
    geolocator = _FakeGeolocator();
    GeolocatorPlatform.instance = geolocator;
    SharedPreferences.setMockInitialValues({});
    AccountDataStore.resetForTesting();
    TripRecoveryStore.resetForTesting();
  });
  tearDown(() {
    GeolocatorPlatform.instance = originalPlatform;
    AccountDataStore.resetForTesting();
  });

  /// Lets a start or stop sequence finish. Its steps alternate between the
  /// store, notifications and the widgets, so several rounds are needed; the
  /// last pumps let a short message go away.
  Future<void> settle(WidgetTester tester) async {
    for (var round = 0; round < 6; round++) {
      await tester.runAsync(pumpEventQueue);
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// Detection is one service for the whole process. It has to be stopped
  /// inside the test that started it, while its timers can still run.
  Future<void> withDetectionStopped(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    try {
      await body();
    } finally {
      if (appAutoDetectionService.isMonitoring) {
        unawaited(appAutoDetectionService.stopMonitoring());
        await settle(tester);
      }
    }
  }

  /// The note the restore after an app restart reads.
  Future<bool> markedAsRunning(WidgetTester tester) async {
    late bool marked;
    await tester.runAsync(() async {
      marked = await TripRecoveryStore().wasMonitoring();
    });
    return marked;
  }

  group('Home', () {
    Future<List<UserPreferences>> pumpHome(
      WidgetTester tester,
      UserPreferences preferences,
    ) async {
      final writes = <UserPreferences>[];
      await tester.pumpWidget(
        _Root(initial: preferences, strings: en, writes: writes),
      );
      await settle(tester);
      return writes;
    }

    _RootState root(WidgetTester tester) =>
        tester.state<_RootState>(find.byType(_Root));

    Future<void> tapDetectionButton(WidgetTester tester) async {
      await tester.tap(
        find.descendant(
          of: find.byType(AutoDetectionCard),
          matching: find.byType(IconButton),
        ),
      );
      await settle(tester);
    }

    testWidgets('leaves the detection setting of a user without Pro alone', (
      tester,
    ) async {
      await withDetectionStopped(tester, () async {
        final writes = await pumpHome(tester, free);

        expect(tester.takeException(), isNull);
        expect(writes, isEmpty);
        expect(root(tester).preferences.autoTripDetectionEnabled, isTrue);
        // The feature itself stays locked.
        expect(find.byType(AutoDetectionCard), findsNothing);
        expect(find.text(en.proAutoDetection), findsOneWidget);
      });
    });

    testWidgets('stops detection without Pro, keeps the setting and leaves '
        'detection marked as running', (tester) async {
      await withDetectionStopped(tester, () async {
        final writes = await pumpHome(
          tester,
          pro.copyWith(autoTripDetectionEnabled: false),
        );
        await tapDetectionButton(tester);
        expect(appAutoDetectionService.isMonitoring, isTrue);
        // Starting on the card is still what switches the setting on.
        expect(writes.single.autoTripDetectionEnabled, isTrue);

        root(tester).setStatus(SubscriptionStatus.free);
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(appAutoDetectionService.isMonitoring, isFalse);
        expect(find.byType(AutoDetectionCard), findsNothing);
        expect(writes, hasLength(1));
        expect(root(tester).preferences.autoTripDetectionEnabled, isTrue);
        expect(await markedAsRunning(tester), isTrue);
      });
    });

    testWidgets('a stop on the card leaves nothing to bring back', (
      tester,
    ) async {
      await withDetectionStopped(tester, () async {
        await pumpHome(tester, pro);
        await tapDetectionButton(tester);
        expect(appAutoDetectionService.isMonitoring, isTrue);
        expect(await markedAsRunning(tester), isTrue);

        await tapDetectionButton(tester);

        expect(appAutoDetectionService.isMonitoring, isFalse);
        expect(await markedAsRunning(tester), isFalse);
      });
    });

    testWidgets('warns about unreliable detection only when it can run', (
      tester,
    ) async {
      const battery = MethodChannel('route_mint_app/battery_optimization');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(battery, (_) async => false);
      addTearDown(() => messenger.setMockMethodCallHandler(battery, null));

      await withDetectionStopped(tester, () async {
        await pumpHome(tester, free);
        // The setting is still on, but nothing runs without Pro.
        expect(find.text(en.trackingSetupWarningTitle), findsNothing);

        root(tester).setStatus(SubscriptionStatus.pro);
        await settle(tester);

        expect(find.text(en.trackingSetupWarningTitle), findsOneWidget);
      });
    });
  });

  /// The app shell with a store that knows one customer. Onboarding is left
  /// unfinished so the tests stay clear of the sign-in screen: the restore
  /// belongs to the shell and does not need Home on screen.
  group('the app', () {
    late _Auth auth;
    late AccountSessionService session;
    late FakeGateway gateway;
    late SubscriptionController subscription;

    /// A subscriber whose detection was running when the app last stopped.
    /// [confirmedPro] is the store's answer as an earlier launch saved it;
    /// a new phone has none.
    Future<void> launch(WidgetTester tester, {bool confirmedPro = true}) async {
      await tester.runAsync(() async {
        auth = _Auth();
        session = AccountSessionService(
          auth: auth,
          beforeSwitch: () async {},
          afterSwitch: () {},
        );
        gateway = FakeGateway()..byUser['A'] = activeAnnual;
        subscription = SubscriptionController(
          gateway: gateway,
          clock: () => checkedAt,
        );
        auth.emit('A');
        await session.initialize();
        await PreferencesService().savePreferences(
          UserPreferences.fromCountry(
            Country.canada,
          ).copyWith(autoTripDetectionEnabled: true),
        );
        await TripRecoveryStore().setMonitoring(true);
        if (confirmedPro) {
          final scoped = await AccountDataStore.current.getPreferences();
          await scoped.setString(
            SubscriptionController.snapshotKey,
            jsonEncode(activeAnnual.toJson()),
          );
        }
      });
      addTearDown(() async {
        subscription.dispose();
        session.dispose();
        await auth.controller.close();
        await gateway.close();
      });
      // Detection is only started while the app is in front.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    Future<void> start(WidgetTester tester) async {
      await tester.pumpWidget(
        RouteMintApp(accountSession: session, subscription: subscription),
      );
      await settle(tester);
      expect(find.byType(OnboardingScreen), findsOneWidget);
    }

    Future<bool> storedSetting(WidgetTester tester) async {
      late UserPreferences preferences;
      await tester.runAsync(() async {
        preferences = await PreferencesService().loadPreferences();
      });
      return preferences.autoTripDetectionEnabled;
    }

    /// What Home does when it is shown without Pro; see the Home tests.
    Future<void> stopForWantOfPro(WidgetTester tester) async {
      unawaited(appAutoDetectionService.stopMonitoring(resumable: true));
      await settle(tester);
      expect(appAutoDetectionService.isMonitoring, isFalse);
    }

    testWidgets('brings detection back when the store confirms Pro after '
        'the launch', (tester) async {
      await withDetectionStopped(tester, () async {
        await launch(tester, confirmedPro: false);
        gateway.connectGate = Completer<void>();
        await start(tester);

        // Nothing is saved from an earlier launch, so Pro is unknown so far.
        expect(subscription.isPremium, isFalse);
        expect(appAutoDetectionService.isMonitoring, isFalse);
        expect(await storedSetting(tester), isTrue);

        gateway.connectGate!.complete();
        await settle(tester);

        expect(subscription.isPremium, isTrue);
        expect(appAutoDetectionService.isMonitoring, isTrue);
        expect(await storedSetting(tester), isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });

    testWidgets('brings detection back when the store confirms Pro while '
        'the launch is still at work', (tester) async {
      await withDetectionStopped(tester, () async {
        await launch(tester, confirmedPro: false);
        await start(tester);

        expect(subscription.isPremium, isTrue);
        expect(appAutoDetectionService.isMonitoring, isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });

    testWidgets('brings detection back when Pro returns after a moment '
        'without it', (tester) async {
      await withDetectionStopped(tester, () async {
        await launch(tester);
        await start(tester);
        expect(appAutoDetectionService.isMonitoring, isTrue);

        gateway.push(lapsed);
        await settle(tester);
        expect(subscription.isPremium, isFalse);
        await stopForWantOfPro(tester);

        gateway.push(activeAnnual);
        await settle(tester);

        expect(subscription.isPremium, isTrue);
        expect(appAutoDetectionService.isMonitoring, isTrue);
        expect(await storedSetting(tester), isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });

    testWidgets('brings detection back even when Pro returns while the first '
        'restore still waits for a position', (tester) async {
      await withDetectionStopped(tester, () async {
        geolocator.fix = Completer<Position>();
        await launch(tester);
        await start(tester);
        expect(appAutoDetectionService.isMonitoring, isTrue);

        gateway.push(lapsed);
        await settle(tester);
        await stopForWantOfPro(tester);
        gateway.push(activeAnnual);
        await settle(tester);
        // The restore made at launch has not finished, so this one waits.
        expect(subscription.isPremium, isTrue);
        expect(appAutoDetectionService.isMonitoring, isFalse);

        geolocator.fix!.completeError(const LocationServiceDisabledException());
        await settle(tester);

        expect(appAutoDetectionService.isMonitoring, isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });

    testWidgets('does not undo a stop made by hand when Pro returns', (
      tester,
    ) async {
      await withDetectionStopped(tester, () async {
        await launch(tester);
        await start(tester);
        expect(appAutoDetectionService.isMonitoring, isTrue);

        // The stop button on the Home card.
        unawaited(appAutoDetectionService.stopMonitoring());
        await settle(tester);
        expect(appAutoDetectionService.isMonitoring, isFalse);

        gateway.push(lapsed);
        await settle(tester);
        expect(subscription.isPremium, isFalse);
        gateway.push(activeAnnual);
        await settle(tester);

        expect(subscription.isPremium, isTrue);
        expect(appAutoDetectionService.isMonitoring, isFalse);
        expect(await storedSetting(tester), isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });
  });
}
