import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/preferences/user_preferences.dart';
import 'package:route_mint_app/core/tax/tax_service.dart';
import 'package:route_mint_app/features/whats_new/whats_new_content.dart';
import 'package:route_mint_app/features/whats_new/whats_new_dialog.dart';

import 'subscription/fakes.dart';

void main() {
  final uk = AppStrings(AppLanguage.ukrainian);
  final setUp = UserPreferences.fromCountry(
    Country.usa,
  ).copyWith(onboardingCompleted: true, featureGuideCompleted: true);

  group('who sees the notes', () {
    test('someone who updated from an older version', () {
      // Saved by an older version: no guide flag, no notes flag.
      final json = setUp.toJson()
        ..remove('featureGuideCompleted')
        ..remove('whatsNewSeenVersion');
      expect(shouldShowWhatsNew(UserPreferences.fromJson(json)), isTrue);
    });

    test('not again once closed for this version', () {
      expect(
        shouldShowWhatsNew(
          setUp.copyWith(whatsNewSeenVersion: whatsNewVersion),
        ),
        isFalse,
      );
      // A later version brings them back.
      expect(
        shouldShowWhatsNew(setUp.copyWith(whatsNewSeenVersion: '1.0.0')),
        isTrue,
      );
    });

    test('not a brand-new user, who gets the guide instead', () {
      final fresh = UserPreferences.fromCountry(Country.usa);
      expect(shouldShowWhatsNew(fresh), isFalse);
      expect(
        shouldShowWhatsNew(fresh.copyWith(onboardingCompleted: true)),
        isFalse,
      );
    });

    test('the seen version survives a save and reload', () {
      final seen = setUp.copyWith(whatsNewSeenVersion: whatsNewVersion);
      expect(
        UserPreferences.fromJson(seen.toJson()).whatsNewSeenVersion,
        whatsNewVersion,
      );
    });
  });

  test('the notes are for the version being released', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([0-9.]+)\+',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(whatsNewVersion, version);
  });

  // The notes depend on whether the build sells Pro, so both are checked.
  String build(bool onSale) =>
      onSale ? 'a build that sells Pro' : 'a build without a store';

  for (final onSale in [true, false]) {
    test('${build(onSale)}: every language lists the same changes, none '
        'blank', () {
      final count = whatsNewItems(
        AppLanguage.english,
        storeEnabled: onSale,
      ).length;
      expect(count, greaterThan(0));
      for (final language in AppLanguage.values) {
        final items = whatsNewItems(language, storeEnabled: onSale);
        expect(items, hasLength(count), reason: '$language');
        for (final item in items) {
          expect(item.title.trim(), isNotEmpty, reason: '$language');
          expect(item.body.trim(), isNotEmpty, reason: '$language');
        }
      }
    });
  }

  // This version's notes are about the paid subscription: what needs Pro,
  // the plans, the trial, promo codes. A build without a store sells none
  // of that and keeps every Pro feature open.
  test('a build without a store says what its Pro screen says', () {
    for (final language in AppLanguage.values) {
      final s = AppStrings(language);
      final notes = whatsNewItems(language, storeEnabled: false);
      expect(notes, hasLength(1), reason: '$language');
      expect(notes.single.title, s.proFreeNowTitle, reason: '$language');
      expect(notes.single.body, s.proFreeNowBody, reason: '$language');

      // And a build that sells Pro never says it is free.
      for (final item in whatsNewItems(language, storeEnabled: true)) {
        expect(item.title, isNot(s.proFreeNowTitle), reason: '$language');
        expect(item.body, isNot(s.proFreeNowBody), reason: '$language');
      }
    }
  });

  Widget gateHost(
    UserPreferences prefs,
    VoidCallback onSeen, {
    TextScaler textScaler = TextScaler.noScaling,
    AppLanguage language = AppLanguage.ukrainian,
  }) => MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: child!,
    ),
    home: WhatsNewGate(
      preferences: prefs,
      strings: AppStrings(language),
      onSeen: onSeen,
      child: const Scaffold(body: Text('main')),
    ),
  );

  /// The window asks the app-wide controller which notes are true.
  void useBuild({required bool onSale}) => useAppSubscription(
    onSale ? subscriptionWithStore() : subscriptionWithoutStore(),
  );

  testWidgets('opens over the app after an update and closes with the X', (
    tester,
  ) async {
    useBuild(onSale: true);
    var seen = 0;
    await tester.pumpWidget(gateHost(setUp, () => seen++));
    await tester.pumpAndSettle();

    expect(find.text(uk.whatsNewTitle(whatsNewVersion)), findsOneWidget);
    for (final item in whatsNewItems(
      AppLanguage.ukrainian,
      storeEnabled: true,
    )) {
      expect(find.text(item.title), findsOneWidget);
      expect(find.text(item.body), findsOneWidget);
    }
    expect(seen, 0);

    await tester.tap(find.byTooltip(uk.close));
    await tester.pumpAndSettle();
    expect(find.byType(WhatsNewDialog), findsNothing);
    expect(find.text('main'), findsOneWidget);
    expect(seen, 1);
  });

  testWidgets('a build without a store is not told that Pro has to be '
      'bought', (tester) async {
    useBuild(onSale: false);
    await tester.pumpWidget(gateHost(setUp, () {}));
    await tester.pumpAndSettle();

    expect(find.text(uk.whatsNewTitle(whatsNewVersion)), findsOneWidget);
    expect(find.text(uk.proFreeNowTitle), findsOneWidget);
    expect(find.text(uk.proFreeNowBody), findsOneWidget);
    // Nothing about plans, a trial or promo codes: none can be used there.
    for (final item in whatsNewItems(
      AppLanguage.ukrainian,
      storeEnabled: true,
    )) {
      expect(find.text(item.title), findsNothing);
      expect(find.text(item.body), findsNothing);
    }
  });

  testWidgets('the close button sits in the top right corner', (tester) async {
    useBuild(onSale: true);
    await tester.pumpWidget(gateHost(setUp, () {}));
    await tester.pumpAndSettle();

    // The window itself, not the full-screen area around it.
    final dialog = tester.getRect(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );
    final close = tester.getRect(find.byTooltip(uk.close));
    expect(close.right, greaterThan(dialog.right - 24));
    expect(close.top, lessThan(dialog.top + 24));
  });

  testWidgets('stays away once seen', (tester) async {
    var seen = 0;
    await tester.pumpWidget(
      gateHost(
        setUp.copyWith(whatsNewSeenVersion: whatsNewVersion),
        () => seen++,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(WhatsNewDialog), findsNothing);
    expect(seen, 0);
  });

  for (final onSale in [true, false]) {
    testWidgets('${build(onSale)}: every language fits 320x568 at 3x text, '
        'X still reachable', (tester) async {
      useBuild(onSale: onSale);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final language in AppLanguage.values) {
        var seen = 0;
        // Keyed so each language gets a fresh gate that shows the notes.
        await tester.pumpWidget(
          KeyedSubtree(
            key: ValueKey(language),
            child: gateHost(
              setUp,
              () => seen++,
              language: language,
              textScaler: const TextScaler.linear(3),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$language');
        // The notes on screen are the ones this build is meant to show.
        for (final item in whatsNewItems(language, storeEnabled: onSale)) {
          expect(find.text(item.title), findsOneWidget, reason: '$language');
        }

        await tester.drag(
          find.descendant(
            of: find.byType(WhatsNewDialog),
            matching: find.byType(SingleChildScrollView),
          ),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$language');

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        expect(find.byType(WhatsNewDialog), findsNothing, reason: '$language');
        expect(seen, greaterThanOrEqualTo(1), reason: '$language');
      }
    });
  }
}
