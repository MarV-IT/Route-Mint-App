import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/app/navigation.dart';
import 'package:route_mint_app/core/auth/account_session_service.dart';
import 'package:route_mint_app/core/auth/auth_service.dart';
import 'package:route_mint_app/core/backup/cloud_backup_service.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/location/trip_recovery_store.dart';
import 'package:route_mint_app/core/preferences/preferences_service.dart';
import 'package:route_mint_app/core/preferences/user_preferences.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/core/subscription/subscription_controller.dart';
import 'package:route_mint_app/core/tax/tax_service.dart';
import 'package:route_mint_app/features/reports/reports_screen.dart';
import 'package:route_mint_app/features/whats_new/whats_new_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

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

/// The whole app, past onboarding and sign-in, with a store that knows one
/// customer. Someone is on a tab, has chosen something there that is not
/// saved anywhere, and Pro switches on or off under them: after a purchase
/// made from that very tab, a renewal that failed, a refund.
void main() {
  const en = AppStrings(AppLanguage.english);

  late GeolocatorPlatform originalPlatform;
  late _Auth auth;
  late AccountSessionService session;
  late FakeGateway gateway;
  late SubscriptionController subscription;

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
    for (var round = 0; round < 6; round++) {
      await tester.runAsync(pumpEventQueue);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  /// Starts the app for a signed-in user without Pro who finished onboarding
  /// and the feature guide and has seen the notes of this version.
  Future<void> launch(WidgetTester tester) async {
    // Tall enough for the period selector of Reports to be built.
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      auth = _Auth();
      session = AccountSessionService(
        auth: auth,
        beforeSwitch: () async {},
        afterSwitch: () {},
      );
      gateway = FakeGateway();
      subscription = SubscriptionController(
        gateway: gateway,
        clock: () => checkedAt,
        // A retry left waiting would outlive the widget tree of a test.
        refreshRetryDelays: const [],
      );
      auth.emit('A');
      await session.initialize();
      await PreferencesService().savePreferences(
        UserPreferences.fromCountry(Country.canada).copyWith(
          onboardingCompleted: true,
          featureGuideCompleted: true,
          whatsNewSeenVersion: whatsNewVersion,
        ),
      );
    });
    addTearDown(() async {
      subscription.dispose();
      session.dispose();
      await auth.controller.close();
      await gateway.close();
    });
    // The help texts on the tabs reach the app-wide controller.
    appSubscription = subscription;
    addTearDown(() => appSubscription = const UnchosenSubscription());

    await tester.pumpWidget(
      RouteMintApp(
        accountSession: session,
        subscription: subscription,
        authService: AuthService(auth: auth, session: session),
        homeCloudBackupService: CloudBackupService(auth: _SignedOut()),
      ),
    );
    await settle(tester);
    expect(find.byType(MainNavigationScreen), findsOneWidget);
    expect(subscription.isPremium, isFalse);
  }

  final periodSelector = find.byType(SegmentedButton<ReportPeriodType>);

  Set<ReportPeriodType> chosenPeriod(WidgetTester tester) =>
      tester.widget<SegmentedButton<ReportPeriodType>>(periodSelector).selected;

  SubscriptionStatus statusOnReports(WidgetTester tester) => tester
      .widget<ReportsScreen>(find.byType(ReportsScreen))
      .preferences
      .subscriptionStatus;

  /// Opens Reports and switches the report to a custom period.
  Future<void> chooseCustomPeriodOnReports(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await settle(tester);
    expect(chosenPeriod(tester), {ReportPeriodType.thisMonth});

    final custom = find.descendant(
      of: periodSelector,
      matching: find.text(en.customRange),
    );
    await tester.ensureVisible(custom);
    await tester.tap(custom);
    await settle(tester);
    expect(chosenPeriod(tester), {ReportPeriodType.custom});
    expect(find.text(en.selectDateRange), findsOneWidget);
  }

  testWidgets('Reports keeps the chosen period when Pro switches on', (
    tester,
  ) async {
    await launch(tester);
    await chooseCustomPeriodOnReports(tester);
    final reports = tester.state(find.byType(ReportsScreen));

    // The purchase went through.
    gateway.push(activeAnnual);
    await settle(tester);

    expect(subscription.isPremium, isTrue);
    // Pro did reach the open tab ...
    expect(statusOnReports(tester), SubscriptionStatus.pro);
    // ... and the tab is the same one, as the user left it.
    expect(chosenPeriod(tester), {ReportPeriodType.custom});
    expect(find.text(en.selectDateRange), findsOneWidget);
    expect(tester.state(find.byType(ReportsScreen)), same(reports));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Reports keeps the chosen period when Pro switches off', (
    tester,
  ) async {
    await launch(tester);
    gateway.push(activeAnnual);
    await settle(tester);
    expect(subscription.isPremium, isTrue);
    await chooseCustomPeriodOnReports(tester);
    final reports = tester.state(find.byType(ReportsScreen));

    // The subscription is over.
    gateway.push(
      stateWith(entitled: false, expiresAt: checkedAt, willRenew: false),
    );
    await settle(tester);

    expect(subscription.isPremium, isFalse);
    expect(statusOnReports(tester), SubscriptionStatus.free);
    expect(chosenPeriod(tester), {ReportPeriodType.custom});
    expect(tester.state(find.byType(ReportsScreen)), same(reports));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
