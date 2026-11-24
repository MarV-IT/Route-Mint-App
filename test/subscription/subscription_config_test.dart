import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/core/preferences/user_preferences.dart';
import 'package:route_mint_app/core/subscription/subscription_config.dart';
import 'package:route_mint_app/core/subscription/subscription_controller.dart';

/// The keys in [SubscriptionConfig] decide what a release sells. This is the
/// one test file that follows them; every other test says for itself whether
/// the store is on.
void main() {
  const keys = [
    ('Android', SubscriptionConfig.androidApiKey, 'goog_'),
    ('iOS', SubscriptionConfig.iosApiKey, 'appl_'),
  ];

  for (final (platform, key, prefix) in keys) {
    test('the $platform key is empty or a public $prefix key', () {
      expect(
        key.isEmpty || key.startsWith(prefix),
        isTrue,
        reason: 'the $platform key has to start with $prefix',
      );
      expect(key, key.trim(), reason: 'no spaces around the key');
      // The key RevenueCat issued for Android is the prefix and 27 letters
      // or digits, and the App Store key is held to the same shape. A key
      // cut short or damaged in a paste or a merge would still switch the
      // store on, lock Pro and then fail every purchase. Only a purchase
      // on a real build proves the key itself.
      if (key.isNotEmpty) {
        expect(
          key,
          matches(RegExp('^$prefix[A-Za-z0-9]{27}\$')),
          reason: 'the $platform key is not the shape RevenueCat issues',
        );
      }
      // A Test Store key belongs to one debug build, passed with
      // --dart-define; RevenueCat stops a release build that carries one.
      expect(key, isNot(startsWith('test_')));
      // A secret key is for servers: it can change what customers own, and
      // must never be in the app.
      expect(key, isNot(startsWith('sk_')));
    });
  }

  test('today Android has a key and iOS has none', () {
    expect(SubscriptionConfig.androidApiKey, isNotEmpty);
    expect(SubscriptionConfig.iosApiKey, isEmpty);
  });

  test('a test that says nothing about the store cannot follow the keys', () {
    // flutter_test_config.dart stands in for the app-wide controller until
    // a test names the build it is about.
    expect(() => appSubscription.storeEnabled, throwsStateError);
    expect(() => appSubscription.isPremium, throwsStateError);
  });

  group('what a build is given', () {
    // A key passed with --dart-define replaces the key of every platform.
    const override = String.fromEnvironment('REVENUECAT_API_KEY');
    final skip = override.isEmpty
        ? null
        : 'REVENUECAT_API_KEY is set for this run';

    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('each store its own key, any other platform none', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(SubscriptionConfig.apiKey, SubscriptionConfig.androidApiKey);
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(SubscriptionConfig.apiKey, SubscriptionConfig.iosApiKey);

      for (final platform in [
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(SubscriptionConfig.apiKey, isEmpty, reason: '$platform');
        expect(SubscriptionConfig.storeEnabled, isFalse, reason: '$platform');
      }
    }, skip: skip);

    test('today Android sells Pro and iOS keeps it open to everyone', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final android = SubscriptionController.fromConfig();
      addTearDown(android.dispose);
      expect(android.storeEnabled, isTrue);
      expect(android.isTestStore, isFalse);
      // Only the store grants Pro: a saved "pro" counts for nothing.
      for (final stored in SubscriptionStatus.values) {
        expect(android.statusFor(stored), SubscriptionStatus.free);
      }

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final ios = SubscriptionController.fromConfig();
      addTearDown(ios.dispose);
      expect(ios.storeEnabled, isFalse);
      for (final stored in SubscriptionStatus.values) {
        expect(ios.statusFor(stored), SubscriptionStatus.pro);
      }
    }, skip: skip);
  });
}
