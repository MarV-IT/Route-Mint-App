import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/help/help_catalog.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';

import '../subscription/fakes.dart';

/// Words are tokens with at least one letter or digit, so a standalone dash
/// or a French « » is not counted.
int wordCount(String text) => text
    .trim()
    .split(RegExp(r'\s+'))
    .where((t) => RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(t))
    .length;

int sentenceCount(String text) =>
    RegExp(r'[.!?؟](?=\s|$)').allMatches(text.trim()).length;

void main() {
  test('every topic has a text in every language', () {
    for (final topic in HelpTopic.values) {
      for (final language in AppLanguage.values) {
        final entry = helpCatalog[topic]?[language];
        expect(entry, isNotNull, reason: '${topic.id} / $language missing');
        expect(entry!.body.trim(), isNotEmpty);
        expect(entry.example?.trim(), isNot(''));
        expect(
          helpTitle(topic, AppStrings(language)).trim(),
          isNotEmpty,
          reason: '${topic.id} / $language title',
        );
      }
    }
  });

  // The catalog holds the Pro text of a build without store keys; the one
  // for a build that sells Pro has its own test below.
  test('an explanation fits in 60 words, example included', () {
    for (final topic in HelpTopic.values) {
      for (final language in AppLanguage.values) {
        final entry = helpEntry(topic, language, storeEnabled: false);
        final words = wordCount(entry.body) + wordCount(entry.example ?? '');
        expect(
          words,
          lessThanOrEqualTo(60),
          reason: '${topic.id} / $language has $words words',
        );
      }
    }
  });

  test('an explanation is two to four sentences', () {
    for (final topic in HelpTopic.values) {
      for (final language in AppLanguage.values) {
        final sentences = sentenceCount(
          helpEntry(topic, language, storeEnabled: false).body,
        );
        expect(
          sentences,
          inInclusiveRange(2, 4),
          reason: '${topic.id} / $language has $sentences sentences',
        );
      }
    }
  });

  test('a topic has an example in every language or in none', () {
    // Keeps translations from drifting apart, in both Pro texts.
    for (final storeEnabled in [false, true]) {
      for (final topic in HelpTopic.values) {
        final withExample = AppLanguage.values
            .where(
              (l) =>
                  helpEntry(topic, l, storeEnabled: storeEnabled).example !=
                  null,
            )
            .length;
        expect(
          withExample,
          anyOf(0, AppLanguage.values.length),
          reason: '${topic.id}, store ${storeEnabled ? 'on' : 'off'}',
        );
      }
    }
  });

  test('the Pro text for when it is on sale keeps to the same limits', () {
    for (final store in ['App Store', 'Google Play']) {
      for (final language in AppLanguage.values) {
        final entry = premiumOnSaleHelp(store)[language];
        expect(entry, isNotNull, reason: '$language missing');
        final words = wordCount(entry!.body) + wordCount(entry.example ?? '');
        expect(
          words,
          lessThanOrEqualTo(60),
          reason: '$language, $store: $words words',
        );
        expect(
          sentenceCount(entry.body),
          inInclusiveRange(2, 4),
          reason: '$language, $store',
        );
      }
    }
  });

  group('the Pro text for when it is on sale', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    // App Review guideline 2.3.10: an iPhone app does not name other mobile
    // platforms. The paywall terms follow the same rule.
    for (final (platform, own, other) in [
      (TargetPlatform.iOS, 'App Store', 'Google Play'),
      (TargetPlatform.android, 'Google Play', 'App Store'),
    ]) {
      test('$platform: names $own and never $other', () {
        debugDefaultTargetPlatformOverride = platform;
        for (final language in AppLanguage.values) {
          final body = helpEntry(
            HelpTopic.premium,
            language,
            storeEnabled: true,
          ).body;
          expect(body, contains(own), reason: '$language');
          expect(body, isNot(contains(other)), reason: '$language');
          expect(body, isNot(contains(r'$')), reason: '$language');
        }
      });
    }
  });

  test('Pro is explained as it is in this build: on sale or not yet', () {
    for (final language in AppLanguage.values) {
      expect(
        helpEntry(HelpTopic.premium, language, storeEnabled: true).body,
        premiumOnSaleHelp('Google Play')[language]!.body,
      );
      expect(
        helpEntry(HelpTopic.premium, language, storeEnabled: false).body,
        helpCatalog[HelpTopic.premium]![language]!.body,
      );
      // Other topics do not depend on the store.
      expect(
        helpEntry(HelpTopic.trips, language, storeEnabled: true).body,
        helpCatalog[HelpTopic.trips]![language]!.body,
      );
    }
  });

  test('left to itself, the Pro text follows the app-wide controller', () {
    // A build without store keys keeps the earlier wording.
    useAppSubscription(subscriptionWithoutStore());
    expect(
      helpEntry(HelpTopic.premium, AppLanguage.english).body,
      helpCatalog[HelpTopic.premium]![AppLanguage.english]!.body,
    );

    useAppSubscription(subscriptionWithStore());
    expect(
      helpEntry(HelpTopic.premium, AppLanguage.english).body,
      premiumOnSaleHelp('Google Play')[AppLanguage.english]!.body,
    );
  });

  test('analytics topic ids are unique and stable', () {
    final ids = HelpTopic.values.map((t) => t.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(ids, [
      'home',
      'trips',
      'add_trip',
      'platforms',
      'reports',
      'charts',
      'premium',
    ]);
  });

  test('the counters behave on the tricky cases', () {
    expect(wordCount('Тут — «Особисті» : 3 хвилини.'), 4);
    expect(sentenceCount('Один. Два! Три? چهار؟'), 4);
    expect(sentenceCount('Uber from 6:00 PM to 2:00 AM'), 0);
  });
}
