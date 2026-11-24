import 'dart:async';

import 'package:route_mint_app/core/subscription/subscription_controller.dart';

import 'subscription/fakes.dart';

/// Runs around every test file. Left alone, the app-wide subscription
/// controller is built from the keys in SubscriptionConfig, and a test that
/// reaches it would follow whatever keys the release carries. Here it is
/// replaced by one that fails on use, so each test says which build it is
/// about; see the helpers in subscription/fakes.dart.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  appSubscription = const UnchosenSubscription();
  await testMain();
}
