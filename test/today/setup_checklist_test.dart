import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/backup/cloud_backup_service.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/location/trip_recovery_store.dart';
import 'package:route_mint_app/core/preferences/user_preferences.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/core/subscription/pro_feature_gate.dart';
import 'package:route_mint_app/core/tax/tax_service.dart';
import 'package:route_mint_app/features/today/today_screen.dart';
import 'package:route_mint_app/features/work_mode/models/work_mode_settings.dart';
import 'package:route_mint_app/features/work_mode/models/work_shift.dart';
import 'package:route_mint_app/features/work_mode/services/work_mode_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeGeolocator extends GeolocatorPlatform {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) =>
      const Stream<Position>.empty();
}

class _SignedOut extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

/// A cloud that answers without Firebase: it holds a backup, or it does not.
class _Cloud extends CloudBackupService {
  _Cloud({required this.hasBackup}) : super(auth: _SignedOut());

  final bool hasBackup;

  @override
  Future<bool> hasCloudBackup() async => hasBackup;
}

/// Holds the preferences as the app shell does, so a test can change the
/// plan while Home stays on screen.
class _Root extends StatefulWidget {
  const _Root({
    required this.initial,
    required this.strings,
    required this.hasBackup,
  });

  final UserPreferences initial;
  final AppStrings strings;
  final bool hasBackup;

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  late UserPreferences preferences = widget.initial;
  late final _cloud = _Cloud(hasBackup: widget.hasBackup);

  /// A change that comes from the store, not from a screen.
  void setStatus(SubscriptionStatus status) => setState(
    () => preferences = preferences.copyWith(subscriptionStatus: status),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: TodayScreen(
        strings: widget.strings,
        unit: preferences.unit,
        preferences: preferences,
        onPreferencesChanged: (changed) =>
            setState(() => preferences = changed),
        onPreferencesRefresh: () async {},
        onStartTrip: () {},
        onAddManually: () {},
        onAddExpense: () {},
        onReviewTrips: () {},
        onCheckPermissions: () async {},
        onOpenFuelLog: () {},
        cloudBackupService: _cloud,
      ),
    ),
  );
}

/// The "Setup checklist" card on Home. Two of its five steps, automatic
/// trip detection and the cloud backup, need Pro.
void main() {
  const en = AppStrings(AppLanguage.english);

  // Onboarding is behind them, so the country step is done; nothing else is.
  final newUser = UserPreferences.fromCountry(
    Country.canada,
  ).copyWith(onboardingCompleted: true, featureGuideCompleted: true);
  final withVehicle = newUser.copyWith(
    vehicleMake: 'Toyota',
    vehicleModel: 'Corolla',
  );

  late GeolocatorPlatform originalPlatform;

  setUp(() {
    originalPlatform = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = _FakeGeolocator();
    SharedPreferences.setMockInitialValues({});
    AccountDataStore.resetForTesting();
    TripRecoveryStore.resetForTesting();
  });
  tearDown(() {
    GeolocatorPlatform.instance = originalPlatform;
    AccountDataStore.resetForTesting();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var round = 0; round < 4; round++) {
      await tester.runAsync(pumpEventQueue);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> saveWorkShift(WidgetTester tester) => tester.runAsync(
    () => WorkModeService().saveSettings(
      WorkModeSettings(isEnabled: true, shifts: [WorkShift.createDefault()]),
    ),
  );

  Future<void> pumpHome(
    WidgetTester tester,
    UserPreferences preferences, {
    bool hasBackup = false,
  }) async {
    // Tall enough for every card of Home to be built.
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _Root(initial: preferences, strings: en, hasBackup: hasBackup),
    );
    await settle(tester);
  }

  _RootState root(WidgetTester tester) =>
      tester.state<_RootState>(find.byType(_Root));

  final card = find.text(en.setupChecklist);

  /// The Pro mark on the step called [label], if it has one.
  Finder proMarkOn(String label) {
    expect(find.text(label), findsOneWidget);
    final row = find
        .ancestor(of: find.text(label), matching: find.byType(Row))
        .first;
    return find.descendant(of: row, matching: find.byType(ProBadge));
  }

  final proSteps = [en.checklistEnableAutoDetection, en.checklistCloudBackup];
  final freeSteps = [
    en.checklistChooseCountry,
    en.checklistAddVehicle,
    en.checklistAddWorkShift,
  ];

  testWidgets('marks the two steps that need Pro for someone without it', (
    tester,
  ) async {
    await pumpHome(tester, newUser);

    expect(card, findsOneWidget);
    for (final step in proSteps) {
      expect(proMarkOn(step), findsOneWidget, reason: step);
    }
    for (final step in freeSteps) {
      expect(proMarkOn(step), findsNothing, reason: step);
    }
  });

  testWidgets('is finished without Pro once the free steps are done', (
    tester,
  ) async {
    await saveWorkShift(tester);
    await pumpHome(tester, withVehicle);

    expect(card, findsNothing);
  });

  testWidgets('stays while a free step is still open', (tester) async {
    // A vehicle, but no work shift.
    await pumpHome(tester, withVehicle);

    expect(card, findsOneWidget);
  });

  testWidgets('comes back with the Pro steps, unmarked, when Pro arrives', (
    tester,
  ) async {
    await saveWorkShift(tester);
    await pumpHome(tester, withVehicle);
    expect(card, findsNothing);

    root(tester).setStatus(SubscriptionStatus.pro);
    await settle(tester);

    expect(card, findsOneWidget);
    for (final step in [...proSteps, ...freeSteps]) {
      expect(proMarkOn(step), findsNothing, reason: step);
    }

    // And leaves again with Pro: the steps it asked for can no longer be done.
    root(tester).setStatus(SubscriptionStatus.free);
    await settle(tester);

    expect(card, findsNothing);
  });

  testWidgets('with Pro is finished only when detection is on and a backup '
      'is made', (tester) async {
    await saveWorkShift(tester);
    final subscriber = withVehicle.copyWith(
      subscriptionStatus: SubscriptionStatus.pro,
    );

    final detecting = subscriber.copyWith(autoTripDetectionEnabled: true);

    // A backup, but detection is still off.
    await pumpHome(tester, subscriber, hasBackup: true);
    expect(card, findsOneWidget);

    // Detection on, but no backup yet.
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpHome(tester, detecting, hasBackup: false);
    expect(card, findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpHome(tester, detecting, hasBackup: true);
    expect(card, findsNothing);
  });
}
