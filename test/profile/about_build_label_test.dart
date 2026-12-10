import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/auth/account_session_service.dart';
import 'package:route_mint_app/core/auth/auth_service.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/localization/app_strings_scope.dart';
import 'package:route_mint_app/core/preferences/user_preferences.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/core/subscription/subscription_config.dart';
import 'package:route_mint_app/core/subscription/subscription_controller.dart';
import 'package:route_mint_app/core/tax/tax_service.dart';
import 'package:route_mint_app/features/profile/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../subscription/fakes.dart';

class _SignedOut extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;

  @override
  Stream<User?> authStateChanges() => const Stream<User?>.empty();
}

/// Profile > About, the line under the app name. Every customer sees it, so
/// a build that sells Pro through a store must not call itself a test build.
void main() {
  const appName = 'MarV Route';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AccountDataStore.resetForTesting();
    PackageInfo.setMockInitialValues(
      appName: appName,
      packageName: 'com.marvroute.app',
      version: '1.0.4',
      buildNumber: '15',
      buildSignature: '',
    );
  });

  Future<void> openAbout(
    WidgetTester tester, {
    required SubscriptionController subscription,
    AppLanguage language = AppLanguage.english,
  }) async {
    final strings = AppStrings(language);
    final auth = _SignedOut();
    final session = AccountSessionService(
      auth: auth,
      beforeSwitch: () async {},
      afterSwitch: () {},
    );
    addTearDown(session.dispose);
    final preferences = UserPreferences.fromCountry(
      Country.canada,
    ).copyWith(onboardingCompleted: true, language: language);

    await tester.pumpWidget(
      MaterialApp(
        // A new screen per language, so nothing is left open from the last.
        key: ValueKey(language),
        builder: (context, child) =>
            AppStringsScope(strings: strings, child: child!),
        home: ProfileScreen(
          strings: strings,
          preferences: preferences,
          selectedUnit: preferences.unit,
          selectedLanguage: language,
          onUnitChanged: (_) {},
          onLanguageChanged: (_) {},
          onPreferencesChanged: (_) {},
          subscription: subscription,
          authService: AuthService(auth: auth, session: session),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final section = find.text(strings.about);
    await tester.scrollUntilVisible(
      section,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(section);
    await tester.pumpAndSettle();
    // The tile under test is on screen: the app name is read from the build.
    expect(find.text(appName), findsOneWidget);
  }

  testWidgets('a build that sells Pro does not call itself a test build, '
      'in any language', (tester) async {
    final subscription = subscriptionWithStore();
    for (final language in AppLanguage.values) {
      await openAbout(tester, subscription: subscription, language: language);
      expect(
        find.text(AppStrings(language).testerBuild),
        findsNothing,
        reason: 'language: ${language.name}',
      );
    }
  });

  testWidgets('a build without store keys does not call itself a test build', (
    tester,
  ) async {
    await openAbout(tester, subscription: subscriptionWithoutStore());

    expect(
      find.text(const AppStrings(AppLanguage.english).testerBuild),
      findsNothing,
    );
  });

  testWidgets('a build made with a Test Store key says it is a test build', (
    tester,
  ) async {
    final gateway = FakeGateway();
    final subscription = SubscriptionController(
      gateway: gateway,
      isTestStore: true,
      refreshRetryDelays: const [],
    );
    addTearDown(() async {
      subscription.dispose();
      await gateway.close();
    });

    await openAbout(tester, subscription: subscription);

    expect(
      find.text(const AppStrings(AppLanguage.english).testerBuild),
      findsOneWidget,
    );
  });

  test('the keys in the source are store keys, not Test Store keys', () {
    // What decides the label in a release: a key that starts with "test_".
    expect(SubscriptionConfig.androidApiKey, isNot(startsWith('test_')));
    expect(SubscriptionConfig.iosApiKey, isNot(startsWith('test_')));
  });
}
