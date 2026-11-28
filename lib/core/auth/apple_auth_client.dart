import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Sign in with Apple. Firebase shows the system Apple sheet on iOS and
/// remains the app's session owner.
class AppleAuthClient {
  AppleAuthClient({this.stalledSignInLimit = const Duration(seconds: 20)});

  /// How long a sign-in may stay unanswered after a confirmation that was
  /// left unfinished. See [_confirmationLeftOpen].
  final Duration stalledSignInLimit;

  /// The Firebase plugin marks an Apple confirmation as open when it starts
  /// and clears the mark only when Apple authorizes (firebase_auth 5.7.0,
  /// FLTFirebaseAuthPlugin.m, isReauthenticatingWithApple). After a
  /// dismissed or failed confirmation the next Apple sign-in of this app run
  /// is treated as that confirmation. With nobody signed in the plugin then
  /// never answers. That attempt clears the mark, so the next one works.
  static bool _confirmationLeftOpen = false;

  @visibleForTesting
  static void resetForTesting() => _confirmationLeftOpen = false;

  /// iOS only. Android would need an Apple Services ID and a web redirect
  /// set up in Firebase before a button there could work.
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  // The email identifies the account, as with the other sign-in methods.
  // The name is not used anywhere, so it is not requested.
  AppleAuthProvider _provider() => AppleAuthProvider()..addScope('email');

  /// Returns null when the user dismisses the Apple sheet.
  ///
  /// Throws a [TimeoutException] when the plugin gives no answer after an
  /// unfinished confirmation. Without it the sign-in screen would stay
  /// locked until the app is closed.
  Future<UserCredential?> signIn(FirebaseAuth auth) => _run(() {
    final request = auth.signInWithProvider(_provider());
    return _confirmationLeftOpen
        ? request.timeout(stalledSignInLimit)
        : request;
  });

  /// Asks the signed-in user to confirm their Apple account again. Firebase
  /// rejects a different Apple ID. Returns null when the sheet is dismissed.
  Future<UserCredential?> reauthenticate(User user) => _run(() {
    _confirmationLeftOpen = true;
    return user.reauthenticateWithProvider(_provider());
  });

  Future<UserCredential?> _run(
    Future<UserCredential> Function() request,
  ) async {
    if (!isSupported) {
      throw UnsupportedError('Sign in with Apple is unavailable');
    }
    try {
      final credential = await request();
      // Apple authorized, and that is what clears the plugin's mark.
      _confirmationLeftOpen = false;
      return credential;
    } on FirebaseAuthException catch (error) {
      if (error.code == 'canceled') return null;
      rethrow;
    }
  }
}
