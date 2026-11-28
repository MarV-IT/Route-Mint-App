import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_session_service.dart';
import 'apple_auth_client.dart';
import 'google_auth_client.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    AccountSessionService? session,
    FlutterSecureStorage? secureStorage,
    GoogleAuthClient? googleAuth,
    AppleAuthClient? appleAuth,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _session = session ?? AccountSessionService.instance,
       _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _googleAuth = googleAuth ?? GoogleAuthClient(),
       _appleAuth = appleAuth ?? AppleAuthClient();

  static const _sessionExpectedKey = 'firebase_auth_session_expected';
  static const _storedEmailKey = 'auth_email';
  static const _storedPasswordKey = 'auth_password';
  final FlutterSecureStorage _secureStorage;
  final FirebaseAuth _auth;
  final AccountSessionService _session;
  final GoogleAuthClient _googleAuth;
  final AppleAuthClient _appleAuth;

  /// Set when the user confirms their Apple account before deletion; lets
  /// the app withdraw its Apple access as that account is removed. The code
  /// works once and only for the account it was issued to.
  ({String uid, String code})? _appleRevocation;

  bool get supportsGoogleSignIn => _googleAuth.isSupported;

  bool get supportsAppleSignIn => _appleAuth.isSupported;

  User? get currentUser =>
      _session.isReady && _session.user?.uid == _auth.currentUser?.uid
      ? _auth.currentUser
      : null;

  User? get rawCurrentUser => _auth.currentUser;

  User? get cachedUser => _session.user;

  Stream<User?> authStateChanges() {
    return _session.changes;
  }

  Future<bool> isSessionExpected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sessionExpectedKey) ?? false;
  }

  Future<void> _setSessionExpected(bool expected) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionExpectedKey, expected);
  }

  Future<void> markSessionExpected() async {
    final user = currentUser;
    final revision = _session.revision;
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (currentUser?.uid == user.uid && revision == _session.revision) {
      await prefs.setBool(_sessionExpectedKey, true);
    }
  }

  Future<void> _saveCredentials(String email, String password) async {
    await _secureStorage.write(key: _storedEmailKey, value: email);
    await _secureStorage.write(key: _storedPasswordKey, value: password);
  }

  Future<void> _clearCredentials() async {
    await _secureStorage.delete(key: _storedEmailKey);
    await _secureStorage.delete(key: _storedPasswordKey);
  }

  Future<bool> hasStoredCredentials() async {
    final email = await _secureStorage.read(key: _storedEmailKey);
    final password = await _secureStorage.read(key: _storedPasswordKey);
    return email?.isNotEmpty == true && password?.isNotEmpty == true;
  }

  Future<User?> _restoreWithStoredCredentials() async {
    final email = await _secureStorage.read(key: _storedEmailKey);
    final password = await _secureStorage.read(key: _storedPasswordKey);
    if (email?.isNotEmpty != true || password?.isNotEmpty != true) {
      return null;
    }

    try {
      final credential = await _auth
          .signInWithEmailAndPassword(email: email!, password: password!)
          .timeout(const Duration(seconds: 6));
      await _session.synchronize();
      await _setSessionExpected(true);
      return credential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential' ||
          e.code == 'user-not-found' ||
          e.code == 'user-disabled') {
        await _clearCredentials();
        await _setSessionExpected(false);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<User?> restoredUser({
    Duration normalTimeout = const Duration(seconds: 2),
    Duration expectedSessionTimeout = const Duration(seconds: 3),
    Duration secureFallbackDelay = const Duration(milliseconds: 800),
  }) async {
    final existing = _auth.currentUser;
    if (existing != null) {
      await _session.synchronize();
      return currentUser;
    }

    final expectedSession = await isSessionExpected();
    final storedCredentials = expectedSession && await hasStoredCredentials();
    final timeout = storedCredentials
        ? secureFallbackDelay
        : expectedSession
        ? expectedSessionTimeout
        : normalTimeout;
    final deadline = DateTime.now().add(timeout);

    while (DateTime.now().isBefore(deadline)) {
      final current = _auth.currentUser;
      if (current != null) {
        await _session.synchronize();
        return currentUser;
      }

      try {
        final user = await _auth.idTokenChanges().first.timeout(
          const Duration(milliseconds: 500),
        );
        if (user != null) {
          await _session.synchronize();
          return currentUser;
        }
      } catch (_) {
        // Firebase Auth can need a brief moment to restore persisted Android
        // state after a cold start. Keep polling until the startup window ends.
      }

      await Future<void>.delayed(const Duration(milliseconds: 250));
    }

    var current = _auth.currentUser;
    if (current != null) {
      await _session.synchronize();
      return currentUser;
    }

    if (expectedSession) {
      current = await _restoreWithStoredCredentials();
      if (current != null) return current;
    }

    return currentUser;
  }

  Future<UserCredential> signUpWithEmail(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _setSessionExpected(true);
    await _saveCredentials(email.trim(), password);
    await _session.synchronize();
    return credential;
  }

  Future<UserCredential> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _setSessionExpected(true);
    await _saveCredentials(email.trim(), password);
    await _session.synchronize();
    return credential;
  }

  Future<void> signOut() async {
    // Finish credential cleanup before Firebase can expose the sign-in screen.
    await _clearCredentials();
    await _setSessionExpected(false);
    await _clearGoogleSession();
    await _auth.signOut();
    await _session.synchronize();
  }

  Future<UserCredential?> signInWithGoogle() async {
    final googleCredential = await _googleAuth.requestCredential();
    if (googleCredential == null) return null;

    final credential = await _auth.signInWithCredential(googleCredential);
    // Never restore a previous password account after a Google session.
    await _clearCredentials();
    await _setSessionExpected(true);
    await _session.synchronize();
    return credential;
  }

  Future<UserCredential?> signInWithApple() async {
    final credential = await _appleAuth.signIn(_auth);
    if (credential == null) return null;

    // Never restore a previous password account after an Apple session.
    await _clearCredentials();
    await _setSessionExpected(true);
    await _session.synchronize();
    return credential;
  }

  Future<void> _clearGoogleSession() async {
    try {
      await _googleAuth.signOut();
    } catch (_) {
      // Native account-chooser cleanup must not undo Firebase sign-out.
    }
  }

  static bool _signedInWith(User user, String providerId) =>
      user.providerData.any((provider) => provider.providerId == providerId);

  /// The Apple sheet exists only where Apple sign-in is offered. Elsewhere
  /// an account that also has Apple is confirmed like any other account,
  /// and Apple access cannot be withdrawn from that device.
  bool _confirmsWithApple(User user) =>
      _appleAuth.isSupported && _signedInWith(user, 'apple.com');

  /// Complete the Google chooser or the Apple sheet before any account data
  /// is removed.
  Future<void> prepareForAccountDeletion() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    if (!_confirmsWithApple(user) && !_signedInWith(user, 'google.com')) {
      return;
    }
    final revision = _session.revision;
    final refreshed = await _reauthenticate(user);
    if (refreshed == null || revision != _session.revision) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
  }

  /// Permanently deletes the signed-in Firebase account.
  ///
  /// Firebase rejects deletion when the sign-in is older than a few minutes,
  /// so on `requires-recent-login` we re-authenticate with the account's
  /// provider and retry once. Google accounts may show an account chooser
  /// and Apple accounts the Apple sheet.
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    final revision = _session.revision;

    try {
      await _revokeAppleAccess(user);
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code != 'requires-recent-login') rethrow;
      final refreshed = await _reauthenticate(user);
      if (refreshed == null || revision != _session.revision) rethrow;
      await _revokeAppleAccess(refreshed);
      await refreshed.delete();
    }

    if (_auth.currentUser == null) {
      await _clearCredentials();
      await _setSessionExpected(false);
      await _clearGoogleSession();
    }
    await _session.synchronize();
  }

  /// Apple requires an app to withdraw its access when an account that
  /// signed in with Apple is deleted. Must run while still signed in.
  Future<void> _revokeAppleAccess(User user) async {
    final pending = _appleRevocation;
    _appleRevocation = null;
    // A code left over from an abandoned deletion belongs to that account.
    if (pending == null || pending.uid != user.uid) return;
    try {
      await _auth.revokeTokenWithAuthorizationCode(pending.code);
    } catch (error) {
      // Deleting the account and its data must not depend on this call;
      // the user can still remove the app under Apple ID settings.
      if (kDebugMode) {
        final reason = error is FirebaseAuthException
            ? '${error.code} ${error.message}'
            : '$error';
        debugPrint('[Auth] Apple access was not withdrawn: $reason');
      }
    }
  }

  Future<User?> _reauthenticate(User user) async {
    if (_auth.currentUser?.uid != user.uid) return null;
    // Apple comes first: only its sheet gives the code that withdraws
    // Apple access, also for an account that has Google as well.
    if (_confirmsWithApple(user)) {
      // Firebase rejects a different Apple ID; never switch users here.
      final confirmed = await _appleAuth.reauthenticate(user);
      if (confirmed == null || _auth.currentUser?.uid != user.uid) return null;
      final code = confirmed.additionalUserInfo?.authorizationCode;
      _appleRevocation = code == null || code.isEmpty
          ? null
          : (uid: user.uid, code: code);
      return user;
    }
    if (_signedInWith(user, 'google.com')) {
      final credential = await _googleAuth.requestCredential();
      if (credential == null || _auth.currentUser?.uid != user.uid) return null;
      // Firebase rejects a different Google account; never switch users here.
      await user.reauthenticateWithCredential(credential);
      return _auth.currentUser?.uid == user.uid ? user : null;
    }

    final email = await _secureStorage.read(key: _storedEmailKey);
    final password = await _secureStorage.read(key: _storedPasswordKey);
    if (email?.isNotEmpty != true || password?.isNotEmpty != true) return null;
    if (_auth.currentUser?.uid != user.uid) return null;

    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email!, password: password!),
    );
    return _auth.currentUser?.uid == user.uid ? user : null;
  }

  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<Map<String, String>> diagnostics() async {
    final raw = _auth.currentUser;
    final cached = cachedUser;
    final expected = await isSessionExpected();
    final storedCredentials = await hasStoredCredentials();
    final values = <String, String>{
      'time': DateTime.now().toIso8601String(),
      'firebaseApps': Firebase.apps.map((app) => app.name).join(', '),
      'sessionExpected': expected.toString(),
      'storedCredentials': storedCredentials.toString(),
      'rawCurrentUser': raw == null ? 'null' : raw.uid,
      'rawEmail': raw?.email ?? 'null',
      'cachedUser': cached == null ? 'null' : cached.uid,
      'cachedEmail': cached?.email ?? 'null',
    };

    if (raw == null) {
      values['idToken'] = 'no raw user';
      return values;
    }

    try {
      final token = await raw.getIdToken().timeout(const Duration(seconds: 4));
      values['idToken'] = token == null ? 'null' : 'ok (${token.length} chars)';
    } catch (e) {
      values['idToken'] = 'error: $e';
    }

    return values;
  }
}
