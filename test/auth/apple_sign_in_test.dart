import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/auth/account_deletion_service.dart';
import 'package:route_mint_app/core/auth/account_session_service.dart';
import 'package:route_mint_app/core/auth/apple_auth_client.dart';
import 'package:route_mint_app/core/auth/auth_service.dart';
import 'package:route_mint_app/core/auth/google_auth_client.dart';
import 'package:route_mint_app/core/backup/cloud_backup_service.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/features/auth/auth_screen.dart';
import 'package:route_mint_app/shared/widgets/legal_consent_notice.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What happened, in order, so tests can check that Apple access is
/// withdrawn before the account disappears.
final _events = <String>[];

class _Provider extends Fake implements UserInfo {
  _Provider(this.providerId);
  @override
  final String providerId;
}

class _Info extends Fake implements AdditionalUserInfo {
  _Info(this.authorizationCode);
  @override
  final String? authorizationCode;
}

class _Credential extends Fake implements UserCredential {
  _Credential(this.user, {String? code}) : additionalUserInfo = _Info(code);
  @override
  final User? user;
  @override
  final AdditionalUserInfo? additionalUserInfo;
}

class _User extends Fake implements User {
  _User(this.uid, {String provider = 'apple.com', List<String>? providers})
    : providers = providers ?? [provider];
  @override
  final String uid;

  /// Every sign-in method linked to the account. One account has several
  /// when the same address was used with more than one of them.
  final List<String> providers;
  @override
  List<UserInfo> get providerData => [
    for (final provider in providers) _Provider(provider),
  ];

  /// Makes the first delete fail the way Firebase does for an old sign-in.
  bool needsRecentLogin = false;
  int deleteCalls = 0;
  void Function()? onDeleted;

  AuthProvider? reauthProvider;
  Object? reauthError;

  @override
  Future<void> delete() async {
    deleteCalls++;
    if (needsRecentLogin) {
      needsRecentLogin = false;
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
    _events.add('delete');
    onDeleted?.call();
  }

  @override
  Future<UserCredential> reauthenticateWithProvider(
    AuthProvider provider,
  ) async {
    reauthProvider = provider;
    if (reauthError != null) throw reauthError!;
    return _Credential(this, code: 'reauth-code');
  }

  /// The Google chooser and the stored password confirm through this call.
  @override
  Future<UserCredential> reauthenticateWithCredential(
    AuthCredential credential,
  ) async {
    _events.add('reauth:${credential.providerId}');
    return _Credential(this);
  }
}

class _Auth extends Fake implements FirebaseAuth {
  final controller = StreamController<User?>.broadcast(sync: true);
  @override
  User? currentUser;
  User? nextUser;
  AuthProvider? signInProvider;
  Object? signInError;
  Object? revokeError;
  int signOutCalls = 0;

  /// Set to play a sign-in that has no answer yet.
  Completer<UserCredential>? pendingSignIn;

  @override
  Stream<User?> authStateChanges() => controller.stream;

  void emit(User? user) {
    currentUser = user;
    controller.add(user);
  }

  @override
  Future<UserCredential> signInWithProvider(AuthProvider provider) async {
    signInProvider = provider;
    if (signInError != null) throw signInError!;
    if (pendingSignIn != null) return pendingSignIn!.future;
    emit(nextUser);
    return _Credential(nextUser, code: 'sign-in-code');
  }

  @override
  Future<void> revokeTokenWithAuthorizationCode(
    String authorizationCode,
  ) async {
    _events.add('revoke:$authorizationCode');
    if (revokeError != null) throw revokeError!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    emit(null);
  }
}

/// Stands in for the Apple sheet.
class _Apple extends Fake implements AppleAuthClient {
  _Apple(this.auth);
  final _Auth auth;

  /// False plays a user who dismisses the sheet.
  bool confirms = true;
  Object? error;
  String? code = 'apple-code';
  int signInCalls = 0;
  int reauthCalls = 0;
  void Function()? onReauth;

  /// False plays a platform where the sign-in result arrives before its
  /// auth event.
  bool announces = true;

  @override
  bool get isSupported => true;

  @override
  Future<UserCredential?> signIn(FirebaseAuth firebase) async {
    signInCalls++;
    if (error != null) throw error!;
    if (!confirms) return null;
    if (announces) {
      auth.emit(auth.nextUser);
    } else {
      auth.currentUser = auth.nextUser;
    }
    return _Credential(auth.nextUser, code: code);
  }

  @override
  Future<UserCredential?> reauthenticate(User user) async {
    reauthCalls++;
    _events.add('confirm');
    onReauth?.call();
    if (error != null) throw error!;
    if (!confirms) return null;
    return _Credential(user, code: code);
  }
}

/// Stands in for the Google account chooser.
class _Google extends Fake implements GoogleAuthClient {
  int requests = 0;

  @override
  bool get isSupported => true;

  @override
  Future<OAuthCredential?> requestCredential() async {
    requests++;
    _events.add('google');
    return GoogleAuthProvider.credential(idToken: 'test-id-token');
  }

  @override
  Future<void> signOut() async {}
}

class _Backup extends Fake implements CloudBackupService {
  int deleteCalls = 0;
  @override
  Future<void> deleteBackupForCurrentUser() async {
    deleteCalls++;
    _events.add('backup');
  }
}

class _ScreenAuth extends Fake implements AuthService {
  _ScreenAuth({this.apple = true});
  final bool apple;
  Future<UserCredential?> Function()? onApple;
  Future<UserCredential?> Function()? onGoogle;
  Future<UserCredential> Function()? onEmail;
  Future<void> Function()? onReset;
  @override
  bool get supportsAppleSignIn => apple;
  @override
  bool get supportsGoogleSignIn => true;
  @override
  Future<UserCredential?> signInWithApple() => onApple!();
  @override
  Future<UserCredential?> signInWithGoogle() => onGoogle!();
  @override
  Future<UserCredential> signInWithEmail(String email, String password) =>
      onEmail!();
  @override
  Future<void> sendPasswordResetEmail(String email) => onReset!();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Auth auth;
  late _Apple apple;
  late _Google google;
  late AccountSessionService session;
  late AuthService service;
  const storage = FlutterSecureStorage();

  setUp(() async {
    _events.clear();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'auth_email': 'previous@example.test',
      'auth_password': 'previous-password',
    });
    AccountDataStore.resetForTesting();
    AppleAuthClient.resetForTesting();
    auth = _Auth();
    apple = _Apple(auth);
    google = _Google();
    session = AccountSessionService(
      auth: auth,
      beforeSwitch: () async {},
      afterSwitch: () {},
    );
    service = AuthService(
      auth: auth,
      session: session,
      appleAuth: apple,
      googleAuth: google,
    );
    auth.emit(null);
    await session.initialize();
  });

  tearDown(() async {
    session.dispose();
    await auth.controller.close();
    AccountDataStore.resetForTesting();
  });

  Future<_User> signedIn(_User user) async {
    auth.emit(user);
    await session.synchronize();
    return user;
  }

  AccountDeletionService deletionWith(_Backup backup) =>
      AccountDeletionService(authService: service, cloudBackupService: backup);

  group('signing in', () {
    test(
      'opens a Firebase session and drops the old password fallback',
      () async {
        final user = _User('apple-uid');
        auth.nextUser = user;

        final result = await service.signInWithApple();

        expect(result?.user, same(user));
        expect(service.currentUser?.uid, 'apple-uid');
        expect(await service.isSessionExpected(), isTrue);
        expect(await storage.read(key: 'auth_email'), isNull);
        expect(await storage.read(key: 'auth_password'), isNull);
      },
    );

    test('the session is ready even when the result comes before the auth '
        'event', () async {
      auth.nextUser = _User('apple-uid');
      apple.announces = false;

      await service.signInWithApple();

      expect(service.currentUser?.uid, 'apple-uid');
    });

    test('dismissing the Apple sheet changes nothing', () async {
      final existing = await signedIn(_User('existing', provider: 'password'));
      apple.confirms = false;

      expect(await service.signInWithApple(), isNull);

      expect(service.currentUser, same(existing));
      expect(await service.isSessionExpected(), isFalse);
      expect(await storage.read(key: 'auth_password'), 'previous-password');
    });

    test('a failure is reported and leaves no half-made session', () async {
      apple.error = FirebaseAuthException(code: 'network-request-failed');

      await expectLater(
        service.signInWithApple(),
        throwsA(isA<FirebaseAuthException>()),
      );

      expect(service.currentUser, isNull);
      expect(await service.isSessionExpected(), isFalse);
      expect(await storage.read(key: 'auth_password'), 'previous-password');
    });
  });

  group('deleting an Apple account', () {
    test('confirms with Apple first, then withdraws access before the '
        'account is removed', () async {
      final user = await signedIn(_User('apple-uid'))
        ..onDeleted = () => auth.emit(null);
      final backup = _Backup();

      await deletionWith(backup).deleteAccountAndData();

      // Nothing is touched until the user has confirmed, and access must be
      // withdrawn while the account still exists.
      expect(_events, ['confirm', 'backup', 'revoke:apple-code', 'delete']);
      expect(user.deleteCalls, 1);
      expect(service.currentUser, isNull);
      expect(await service.isSessionExpected(), isFalse);
    });

    test(
      'dismissing the Apple sheet keeps the account and its backup',
      () async {
        final user = await signedIn(_User('apple-uid'));
        apple.confirms = false;
        final backup = _Backup();

        await expectLater(
          deletionWith(backup).deleteAccountAndData(),
          throwsA(isA<FirebaseAuthException>()),
        );

        expect(backup.deleteCalls, 0);
        expect(user.deleteCalls, 0);
        expect(_events, ['confirm']);
        expect(service.currentUser, same(user));
      },
    );

    test('a different Apple ID cannot delete this account', () async {
      final user = await signedIn(_User('apple-uid'));
      apple.error = FirebaseAuthException(code: 'user-mismatch');
      final backup = _Backup();

      await expectLater(
        deletionWith(backup).deleteAccountAndData(),
        throwsA(isA<FirebaseAuthException>()),
      );

      expect(backup.deleteCalls, 0);
      expect(user.deleteCalls, 0);
      expect(service.currentUser, same(user));
    });

    test(
      'switching accounts while the sheet is open deletes neither',
      () async {
        final user = await signedIn(_User('apple-uid'));
        final other = _User('another-uid');
        apple.onReauth = () => auth.emit(other);
        final backup = _Backup();

        await expectLater(
          deletionWith(backup).deleteAccountAndData(),
          throwsA(anything),
        );

        expect(backup.deleteCalls, 0);
        expect(user.deleteCalls, 0);
        expect(other.deleteCalls, 0);
        expect(_events, isNot(contains(startsWith('revoke'))));
      },
    );

    test(
      'still deletes when Apple cannot be reached to withdraw access',
      () async {
        final user = await signedIn(_User('apple-uid'))
          ..onDeleted = () => auth.emit(null);
        auth.revokeError = FirebaseAuthException(
          code: 'network-request-failed',
        );

        await deletionWith(_Backup()).deleteAccountAndData();

        expect(user.deleteCalls, 1);
        expect(service.currentUser, isNull);
      },
    );

    test('an old sign-in is confirmed again, then deleted once', () async {
      final user = await signedIn(_User('apple-uid'))
        ..needsRecentLogin = true
        ..onDeleted = () => auth.emit(null);

      await service.deleteAccount();

      expect(apple.reauthCalls, 1);
      expect(user.deleteCalls, 2);
      expect(_events, ['confirm', 'revoke:apple-code', 'delete']);
    });

    test('a code from an abandoned deletion is never sent for another '
        'account', () async {
      await signedIn(_User('apple-uid'));
      await service.prepareForAccountDeletion();
      // The deletion stops here. Someone else then deletes their own
      // account through the same service.
      final other = await signedIn(_User('other-uid', provider: 'password'))
        ..onDeleted = () => auth.emit(null);
      _events.clear();

      await service.deleteAccount();

      expect(other.deleteCalls, 1);
      expect(_events, ['delete']);
    });

    test('a code is sent once, not again on a second attempt', () async {
      final user = await signedIn(_User('apple-uid'));
      await service.prepareForAccountDeletion();
      // First attempt fails after the code was sent.
      user.needsRecentLogin = true;
      apple.confirms = false;
      await expectLater(
        service.deleteAccount(),
        throwsA(isA<FirebaseAuthException>()),
      );
      expect(_events.where((e) => e == 'revoke:apple-code'), hasLength(1));

      // The retry confirms again and gets a fresh code of its own.
      apple
        ..confirms = true
        ..code = 'second-code';
      user
        ..needsRecentLogin = true
        ..onDeleted = () => auth.emit(null);
      await service.deleteAccount();

      expect(_events.where((e) => e == 'revoke:apple-code'), hasLength(1));
      expect(_events.last, 'delete');
      expect(_events, contains('revoke:second-code'));
    });

    test('an account that also has Google is still confirmed with Apple, so '
        'Apple access is withdrawn', () async {
      for (final providers in [
        ['google.com', 'apple.com'],
        ['apple.com', 'google.com'],
      ]) {
        _events.clear();
        final user = await signedIn(_User('linked-uid', providers: providers))
          ..onDeleted = () => auth.emit(null);

        await deletionWith(_Backup()).deleteAccountAndData();

        expect(_events, [
          'confirm',
          'backup',
          'revoke:apple-code',
          'delete',
        ], reason: '$providers');
        expect(google.requests, 0, reason: '$providers');
        expect(user.deleteCalls, 1, reason: '$providers');
      }
    });

    test('with no code from Apple there is nothing to withdraw', () async {
      for (final code in [null, '']) {
        _events.clear();
        apple.code = code;
        final user = await signedIn(_User('apple-uid'))
          ..onDeleted = () => auth.emit(null);

        await deletionWith(_Backup()).deleteAccountAndData();

        expect(_events, ['confirm', 'backup', 'delete'], reason: '"$code"');
        expect(user.deleteCalls, 1, reason: '"$code"');
      }
    });

    test('a confirmation without a code drops the code of an earlier '
        'attempt', () async {
      final user = await signedIn(_User('apple-uid'));
      user.onDeleted = () => auth.emit(null);
      await service.prepareForAccountDeletion();
      apple.code = null;
      await service.prepareForAccountDeletion();

      await service.deleteAccount();

      expect(_events, ['confirm', 'confirm', 'delete']);
    });

    test('another account appearing behind the sheet stops the '
        'confirmation', () async {
      await signedIn(_User('apple-uid'));
      // Firebase already holds someone else, the app has not caught up.
      apple.onReauth = () => auth.currentUser = _User('another-uid');

      await expectLater(
        service.prepareForAccountDeletion(),
        throwsA(
          isA<FirebaseAuthException>().having(
            (e) => e.code,
            'code',
            'requires-recent-login',
          ),
        ),
      );
    });

    test('an account that left and came back behind the sheet stops the '
        'confirmation', () async {
      final user = await signedIn(_User('apple-uid'));
      apple.onReauth = () {
        auth.emit(_User('another-uid'));
        auth.emit(user);
      };

      await expectLater(
        service.prepareForAccountDeletion(),
        throwsA(
          isA<FirebaseAuthException>().having(
            (e) => e.code,
            'code',
            'requires-recent-login',
          ),
        ),
      );
    });

    test('a failed withdrawal is written to the debug log, without the '
        'code', () async {
      final printed = <String>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add('$message');
      addTearDown(() => debugPrint = original);
      final user = await signedIn(_User('apple-uid'));
      user.onDeleted = () => auth.emit(null);
      auth.revokeError = FirebaseAuthException(code: 'invalid-credential');

      await deletionWith(_Backup()).deleteAccountAndData();

      final line = printed.singleWhere((line) => line.contains('[Auth]'));
      expect(line, contains('Apple access was not withdrawn'));
      expect(line, contains('invalid-credential'));
      expect(printed.join('\n'), isNot(contains('apple-code')));
    });
  });

  group('where the Apple sheet does not exist', () {
    late AuthService android;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      android = AuthService(
        auth: auth,
        session: session,
        appleAuth: AppleAuthClient(),
        googleAuth: google,
      );
    });

    tearDown(() => debugDefaultTargetPlatformOverride = null);

    AccountDeletionService deletion() => AccountDeletionService(
      authService: android,
      cloudBackupService: _Backup(),
    );

    test('an account with Apple and a password is deleted with the stored '
        'password', () async {
      final user =
          await signedIn(
              _User('linked-uid', providers: ['apple.com', 'password']),
            )
            ..needsRecentLogin = true
            ..onDeleted = () => auth.emit(null);

      await deletion().deleteAccountAndData();

      expect(_events, ['backup', 'reauth:password', 'delete']);
      expect(user.deleteCalls, 2);
      expect(android.currentUser, isNull);
    });

    test('an account with Apple and Google is confirmed with Google', () async {
      final user =
          await signedIn(
              _User('linked-uid', providers: ['apple.com', 'google.com']),
            )
            ..onDeleted = () => auth.emit(null);

      await deletion().deleteAccountAndData();

      // No Apple code can be had here, so there is nothing to withdraw.
      expect(_events, ['google', 'reauth:google.com', 'backup', 'delete']);
      expect(user.deleteCalls, 1);
    });
  });

  test('deleting a password account never opens the Apple sheet', () async {
    final user = await signedIn(_User('password-uid', provider: 'password'))
      ..onDeleted = () => auth.emit(null);

    await deletionWith(_Backup()).deleteAccountAndData();

    expect(apple.reauthCalls, 0);
    expect(_events, ['backup', 'delete']);
    expect(user.deleteCalls, 1);
  });

  group('AppleAuthClient', () {
    final client = AppleAuthClient();

    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('is offered on iOS only', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(client.isSupported, isTrue);
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(client.isSupported, isFalse, reason: '$platform');
      }
    });

    test('asks Apple for the email and nothing else', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      auth.nextUser = _User('apple-uid');

      final result = await client.signIn(auth);

      expect(result?.user?.uid, 'apple-uid');
      final provider = auth.signInProvider! as AppleAuthProvider;
      expect(provider.providerId, 'apple.com');
      expect(provider.scopes, ['email']);
    });

    test('a dismissed sheet is not an error', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      auth.signInError = FirebaseAuthException(code: 'canceled');
      expect(await client.signIn(auth), isNull);

      final user = _User('apple-uid')
        ..reauthError = FirebaseAuthException(code: 'canceled');
      expect(await client.reauthenticate(user), isNull);
    });

    test('real failures are passed on', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      auth.signInError = FirebaseAuthException(code: 'operation-not-allowed');
      await expectLater(
        client.signIn(auth),
        throwsA(
          isA<FirebaseAuthException>().having(
            (e) => e.code,
            'code',
            'operation-not-allowed',
          ),
        ),
      );
    });

    test('confirming again goes through Apple and returns the code', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final user = _User('apple-uid');

      final result = await client.reauthenticate(user);

      expect(user.reauthProvider, isA<AppleAuthProvider>());
      expect(result?.additionalUserInfo?.authorizationCode, 'reauth-code');
    });

    test('never reaches Firebase where it is not offered', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await expectLater(client.signIn(auth), throwsUnsupportedError);
      expect(auth.signInProvider, isNull);
    });

    // The Firebase plugin gives no answer to the first Apple sign-in that
    // follows a confirmation the user did not finish.
    group('after an unfinished confirmation', () {
      const limit = Duration(milliseconds: 60);
      final quick = AppleAuthClient(stalledSignInLimit: limit);

      Future<void> leaveConfirmationOpen(String code) async {
        final user = _User('apple-uid')
          ..reauthError = FirebaseAuthException(code: code);
        try {
          await quick.reauthenticate(user);
        } on FirebaseAuthException catch (_) {
          // A failed sheet leaves the plugin in the same state.
        }
      }

      /// True when the sign-in is still waiting after the limit has passed.
      Future<bool> stillWaits(Future<UserCredential?> signIn) async {
        var answered = false;
        unawaited(
          signIn.then((_) => answered = true, onError: (_) => answered = true),
        );
        await Future<void>.delayed(limit * 4);
        return !answered;
      }

      test(
        'an unanswered sign-in ends as a failure and the next one works',
        () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          for (final code in ['canceled', 'failed']) {
            AppleAuthClient.resetForTesting();
            await leaveConfirmationOpen(code);

            auth.pendingSignIn = Completer<UserCredential>();
            await expectLater(
              quick.signIn(auth),
              throwsA(isA<TimeoutException>()),
              reason: code,
            );

            auth
              ..pendingSignIn = null
              ..nextUser = _User('apple-uid');
            expect((await quick.signIn(auth))?.user?.uid, 'apple-uid');

            // Answered once, so a slow Apple sheet is given its time again.
            auth.pendingSignIn = Completer<UserCredential>();
            expect(await stillWaits(quick.signIn(auth)), isTrue, reason: code);
          }
        },
        timeout: const Timeout(Duration(seconds: 10)),
      );

      test(
        'dismissing the sign-in sheet keeps the next attempt guarded',
        () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          await leaveConfirmationOpen('canceled');
          auth.signInError = FirebaseAuthException(code: 'canceled');
          expect(await quick.signIn(auth), isNull);

          auth
            ..signInError = null
            ..pendingSignIn = Completer<UserCredential>();
          await expectLater(
            quick.signIn(auth),
            throwsA(isA<TimeoutException>()),
          );
        },
        timeout: const Timeout(Duration(seconds: 10)),
      );

      test('a finished confirmation needs no guard', () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        await leaveConfirmationOpen('canceled');
        expect(await quick.reauthenticate(_User('apple-uid')), isNotNull);

        auth.pendingSignIn = Completer<UserCredential>();
        expect(await stillWaits(quick.signIn(auth)), isTrue);
      });

      test('an ordinary sign-in may take as long as the user needs', () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        auth.pendingSignIn = Completer<UserCredential>();
        final signIn = quick.signIn(auth);

        expect(await stillWaits(signIn), isTrue);
        auth.pendingSignIn!.complete(_Credential(_User('apple-uid')));
        expect((await signIn)?.user?.uid, 'apple-uid');
      });
    });
  });

  group('sign-in screen', () {
    const strings = AppStrings(AppLanguage.ukrainian);

    Widget screen(
      _ScreenAuth screenAuth, {
      VoidCallback? onAuthenticated,
      Brightness brightness = Brightness.light,
      TextDirection textDirection = TextDirection.ltr,
    }) => MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Directionality(
        textDirection: textDirection,
        child: AuthScreen(
          strings: strings,
          onContinueAsGuest: () {},
          onAuthenticated: onAuthenticated,
          authService: screenAuth,
        ),
      ),
    );

    final appleButton = find.widgetWithText(
      FilledButton,
      strings.continueWithApple,
    );
    final googleButton = find.widgetWithText(
      OutlinedButton,
      strings.continueWithGoogle,
    );
    final emailField = find.widgetWithText(TextField, strings.email);
    const whiteLogo = 'assets/sign_in_with_apple/siwa_logo_white.png';
    const blackLogo = 'assets/sign_in_with_apple/siwa_logo_black.png';

    Finder logo(String asset) => find.descendant(
      of: appleButton,
      matching: find.byWidgetPredicate((widget) {
        if (widget is! Image) return false;
        final image = widget.image;
        return image is AssetImage && image.assetName == asset;
      }),
    );

    testWidgets('shows the Apple button above Google where it is offered', (
      tester,
    ) async {
      await tester.pumpWidget(screen(_ScreenAuth()));
      await tester.ensureVisible(appleButton);

      expect(appleButton, findsOneWidget);
      expect(logo(whiteLogo), findsOneWidget);
      final google = find.widgetWithText(
        OutlinedButton,
        strings.continueWithGoogle,
      );
      expect(
        tester.getTopLeft(appleButton).dy,
        lessThan(tester.getTopLeft(google).dy),
      );
      // At least as prominent as the other sign-in option.
      expect(
        tester.getSize(appleButton).height,
        greaterThanOrEqualTo(tester.getSize(google).height),
      );
      expect(
        tester.getSize(appleButton).width,
        greaterThanOrEqualTo(tester.getSize(google).width),
      );
    });

    testWidgets('has no Apple button where it is not offered', (tester) async {
      await tester.pumpWidget(screen(_ScreenAuth(apple: false)));
      expect(find.text(strings.continueWithApple), findsNothing);
      expect(find.text(strings.continueWithGoogle), findsOneWidget);
    });

    testWidgets('is black on a light screen and white on a dark one', (
      tester,
    ) async {
      // The logo file cannot change its colours, so the button and its title
      // keep theirs too, ready or switched off.
      void expectColours({required Color button, required Color title}) {
        final style = tester.widget<FilledButton>(appleButton).style!;
        for (final states in [
          <WidgetState>{},
          {WidgetState.disabled},
        ]) {
          expect(style.backgroundColor?.resolve(states), button);
          expect(style.foregroundColor?.resolve(states), title);
        }
      }

      await tester.pumpWidget(screen(_ScreenAuth()));
      expectColours(button: Colors.black, title: Colors.white);

      await tester.pumpWidget(
        screen(_ScreenAuth(), brightness: Brightness.dark),
      );
      await tester.pumpAndSettle();
      expectColours(button: Colors.white, title: Colors.black);
    });

    testWidgets('a successful sign-in moves on', (tester) async {
      var authenticated = 0;
      final screenAuth = _ScreenAuth()
        ..onApple = () async => _Credential(_User('apple-uid'));
      await tester.pumpWidget(
        screen(screenAuth, onAuthenticated: () => authenticated++),
      );
      await tester.ensureVisible(appleButton);
      await tester.tap(appleButton);
      await tester.pumpAndSettle();

      expect(authenticated, 1);
      expect(find.text(strings.authenticationFailedTryAgain), findsNothing);
    });

    testWidgets('dismissing the sheet re-enables the buttons, with no error', (
      tester,
    ) async {
      final pending = Completer<UserCredential?>();
      var authenticated = 0;
      final screenAuth = _ScreenAuth()..onApple = () => pending.future;
      await tester.pumpWidget(
        screen(screenAuth, onAuthenticated: () => authenticated++),
      );
      await tester.ensureVisible(appleButton);
      await tester.tap(appleButton);
      await tester.pump();
      // Locked while the Apple sheet is up, so a second tap can't stack.
      expect(tester.widget<FilledButton>(appleButton).onPressed, isNull);

      pending.complete(null);
      await tester.pumpAndSettle();

      expect(authenticated, 0);
      expect(find.text(strings.authenticationFailedTryAgain), findsNothing);
      expect(tester.widget<FilledButton>(appleButton).onPressed, isNotNull);
    });

    testWidgets('a rejected Apple sign-in does not talk about passwords', (
      tester,
    ) async {
      final screenAuth = _ScreenAuth()
        ..onApple = () async =>
            throw FirebaseAuthException(code: 'invalid-credential');
      await tester.pumpWidget(screen(screenAuth));
      await tester.ensureVisible(appleButton);
      await tester.tap(appleButton);
      await tester.pumpAndSettle();

      expect(find.text(strings.authenticationFailedTryAgain), findsOneWidget);
      expect(find.text(strings.authWrongPassword), findsNothing);
    });

    testWidgets('an email already used another way says how to sign in', (
      tester,
    ) async {
      final screenAuth = _ScreenAuth()
        ..onApple = () async => throw FirebaseAuthException(
          code: 'account-exists-with-different-credential',
        );
      await tester.pumpWidget(screen(screenAuth));
      await tester.ensureVisible(appleButton);
      await tester.tap(appleButton);
      await tester.pumpAndSettle();

      expect(find.text(strings.authUseExistingSignIn), findsOneWidget);
    });

    testWidgets('Apple switched off in Firebase is not blamed on the password '
        'sign-in', (tester) async {
      final screenAuth = _ScreenAuth()
        ..onApple = () async =>
            throw FirebaseAuthException(code: 'operation-not-allowed');
      await tester.pumpWidget(screen(screenAuth));
      await tester.ensureVisible(appleButton);
      await tester.tap(appleButton);
      await tester.pumpAndSettle();

      expect(find.text(strings.authSignInMethodUnavailable), findsOneWidget);
      expect(find.text(strings.authOperationNotAllowed), findsNothing);
    });

    testWidgets('a sign-in that got no answer shows a failure and unlocks the '
        'screen', (tester) async {
      final screenAuth = _ScreenAuth()
        ..onApple = () async => throw TimeoutException('no answer');
      await tester.pumpWidget(screen(screenAuth));
      await tester.ensureVisible(appleButton);
      await tester.tap(appleButton);
      await tester.pumpAndSettle();

      expect(find.text(strings.authenticationFailedTryAgain), findsOneWidget);
      expect(tester.widget<FilledButton>(appleButton).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the proportions Apple sets for its button', (
      tester,
    ) async {
      // A larger text setting must not change them.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(screen(_ScreenAuth()));
      final title = find.descendant(
        of: appleButton,
        matching: find.text(strings.continueWithApple),
      );

      expect(
        tester
            .getSize(
              find
                  .descendant(of: appleButton, matching: find.byType(Material))
                  .first,
            )
            .height,
        44,
      );
      expect(
        tester.widget<Text>(title).style?.fontSize,
        closeTo(44 * 0.43, 0.01),
      );
      // One line of that size, not one enlarged by the text setting.
      expect(tester.getSize(title).height, lessThan(44 * 0.43 * 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('is no smaller than the other sign-in buttons', (tester) async {
      await tester.pumpWidget(screen(_ScreenAuth()));
      Size painted(Finder button) => tester.getSize(
        find.descendant(of: button, matching: find.byType(Material)).first,
      );
      final apple = painted(appleButton);

      for (final other in [
        find.widgetWithText(FilledButton, strings.signIn),
        find.widgetWithText(OutlinedButton, strings.continueWithGoogle),
      ]) {
        expect(apple.height, greaterThanOrEqualTo(painted(other).height));
        expect(apple.width, greaterThanOrEqualTo(painted(other).width));
      }
    });

    testWidgets('the e-mail button keeps its height where Apple is not '
        'offered', (tester) async {
      await tester.pumpWidget(screen(_ScreenAuth(apple: false)));

      final signIn = find.widgetWithText(FilledButton, strings.signIn);
      expect(
        tester
            .getSize(
              find
                  .descendant(of: signIn, matching: find.byType(Material))
                  .first,
            )
            .height,
        48,
      );
    });

    testWidgets('a title wider than the button shrinks instead of spilling '
        'over', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(screen(_ScreenAuth()));
      await tester.ensureVisible(appleButton);

      final title = find.descendant(
        of: appleButton,
        matching: find.text(strings.continueWithApple),
      );
      final button = tester.getRect(appleButton);
      final drawn = tester.getRect(title);
      // At its own size the title alone would not fit this button.
      expect(
        tester.renderObject<RenderBox>(title).size.width,
        greaterThan(button.width),
      );
      expect(drawn.left, greaterThanOrEqualTo(button.left));
      // Apple asks for at least 8% of the button's width after the title.
      expect(
        drawn.right,
        lessThanOrEqualTo(button.right - button.width * 0.08 + 0.01),
      );
      // Only the title gives way. The logo file keeps its size.
      expect(tester.getSize(logo(whiteLogo)), const Size(31, 44));
      expect(tester.takeException(), isNull);
    });

    testWidgets('carries Apple\'s logo file, white on black and black on '
        'white', (tester) async {
      // The file is drawn as it comes: no tint, no blending, no fading and
      // no fitting rule that could stretch or cut it.
      void expectUnchanged(String asset) {
        final picture = tester.widget<Image>(logo(asset));
        expect(picture.color, isNull);
        expect(picture.colorBlendMode, isNull);
        expect(picture.opacity, isNull);
        expect(picture.fit, isNull);
      }

      await tester.pumpWidget(screen(_ScreenAuth()));

      expect(logo(whiteLogo), findsOneWidget);
      expect(logo(blackLogo), findsNothing);
      expect(find.byIcon(Icons.apple), findsNothing);
      expectUnchanged(whiteLogo);
      // Shown whole: as tall as the button, at the file's own width, with
      // nothing added above or below it.
      final button = tester.getRect(
        find.descendant(of: appleButton, matching: find.byType(Material)).first,
      );
      final image = tester.getRect(logo(whiteLogo));
      expect(image.size, const Size(31, 44));
      expect(image.top, button.top);
      expect(image.bottom, button.bottom);

      await tester.pumpWidget(
        screen(_ScreenAuth(), brightness: Brightness.dark),
      );
      await tester.pumpAndSettle();
      expect(logo(blackLogo), findsOneWidget);
      expect(logo(whiteLogo), findsNothing);
      expectUnchanged(blackLogo);
    });

    testWidgets('keeps the logo and the title together in the middle', (
      tester,
    ) async {
      await tester.pumpWidget(screen(_ScreenAuth()));

      // The test font is wide enough to fill the button, so the spare room
      // around a real title cannot be measured here. The row's own setting
      // is checked instead.
      expect(
        tester
            .widget<Row>(
              find.descendant(of: appleButton, matching: find.byType(Row)),
            )
            .mainAxisAlignment,
        MainAxisAlignment.center,
      );
      final button = tester.getRect(appleButton);
      final image = tester.getRect(logo(whiteLogo));
      final title = tester.getRect(
        find.descendant(
          of: appleButton,
          matching: find.text(strings.continueWithApple),
        ),
      );
      // The file brings its own space, so the title follows it directly.
      expect(title.left, closeTo(image.right, 0.01));
      expect(title.center.dy, closeTo(button.center.dy, 0.5));
      expect(
        image.left - button.left,
        closeTo(button.right - title.right, 0.01),
      );
    });

    // The app itself lays every language out left to right today, Dari
    // included. This holds the button ready for a right-to-left layout.
    testWidgets('puts the logo on the leading side when the layout runs '
        'right to left', (tester) async {
      await tester.pumpWidget(
        screen(_ScreenAuth(), textDirection: TextDirection.rtl),
      );

      final image = tester.getRect(logo(whiteLogo));
      final title = tester.getRect(
        find.descendant(
          of: appleButton,
          matching: find.text(strings.continueWithApple),
        ),
      );
      expect(image.left, greaterThanOrEqualTo(title.right - 0.01));
    });

    testWidgets('comes before the e-mail form, with the documents above it', (
      tester,
    ) async {
      await tester.pumpWidget(screen(_ScreenAuth()));

      final notice = tester.getRect(find.byType(LegalConsentNotice));
      final apple = tester.getRect(appleButton);
      final google = tester.getRect(googleButton);
      final email = tester.getRect(emailField);
      expect(notice.bottom, lessThanOrEqualTo(apple.top));
      expect(apple.bottom, lessThanOrEqualTo(google.top));
      expect(google.bottom, lessThan(email.top));
      // Apple asks for free space around its button: a tenth of its height.
      expect(apple.top - notice.bottom, greaterThanOrEqualTo(4.4));
      expect(google.top - apple.bottom, greaterThanOrEqualTo(4.4));
    });

    testWidgets('the e-mail form stays first where Apple is not offered', (
      tester,
    ) async {
      await tester.pumpWidget(screen(_ScreenAuth(apple: false)));

      final notice = tester.getRect(find.byType(LegalConsentNotice));
      final email = tester.getRect(emailField);
      final submit = tester.getRect(
        find.widgetWithText(FilledButton, strings.signIn),
      );
      final google = tester.getRect(googleButton);
      final guest = tester.getRect(
        find.widgetWithText(OutlinedButton, strings.continueWithoutAccount),
      );
      expect(email.bottom, lessThan(notice.top));
      expect(notice.bottom, lessThanOrEqualTo(submit.top));
      expect(submit.bottom, lessThan(google.top));
      expect(google.bottom, lessThanOrEqualTo(guest.top));
    });

    testWidgets('where the form comes first a failed Google sign-in is '
        'reported above the documents', (tester) async {
      final screenAuth = _ScreenAuth(apple: false)
        ..onGoogle = () async =>
            throw FirebaseAuthException(code: 'network-request-failed');
      await tester.pumpWidget(screen(screenAuth));
      await tester.ensureVisible(googleButton);
      await tester.tap(googleButton);
      await tester.pumpAndSettle();

      final message = tester.getRect(
        find.text(strings.networkErrorCheckConnection),
      );
      expect(message.top, greaterThan(tester.getRect(emailField).bottom));
      expect(
        message.bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(LegalConsentNotice)).top),
      );
    });

    testWidgets(
      'both buttons are on screen without scrolling on an iPhone SE',
      (tester) async {
        // 375 x 667 with a 20 point status bar. The test font is about twice
        // as wide as a real one, so the texts above the buttons take more
        // lines here than on a phone.
        const size = Size(375, 667);
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.view.padding = const FakeViewPadding(top: 20);
        for (final language in AppLanguage.values) {
          final local = AppStrings(language);
          await tester.pumpWidget(
            MaterialApp(
              home: AuthScreen(
                key: ValueKey(language),
                strings: local,
                onContinueAsGuest: () {},
                authService: _ScreenAuth(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final button in [
            find.widgetWithText(FilledButton, local.continueWithApple),
            find.widgetWithText(OutlinedButton, local.continueWithGoogle),
          ]) {
            final rect = tester.getRect(button);
            expect(rect.top, greaterThanOrEqualTo(20), reason: '$language');
            expect(
              rect.bottom,
              lessThanOrEqualTo(size.height),
              reason: '$language',
            );
            expect(button.hitTestable(), findsOneWidget, reason: '$language');
          }
          expect(tester.takeException(), isNull, reason: '$language');
        }
      },
    );

    testWidgets('a failed Apple sign-in is reported next to the buttons', (
      tester,
    ) async {
      final screenAuth = _ScreenAuth()
        ..onApple = () async =>
            throw FirebaseAuthException(code: 'network-request-failed');
      await tester.pumpWidget(screen(screenAuth));
      await tester.tap(appleButton);
      await tester.pumpAndSettle();

      final message = tester.getRect(
        find.text(strings.networkErrorCheckConnection),
      );
      expect(
        message.top,
        greaterThanOrEqualTo(tester.getRect(googleButton).bottom),
      );
      expect(message.bottom, lessThan(tester.getRect(emailField).top));
    });

    testWidgets('Google shows its progress and its failure next to the '
        'buttons too', (tester) async {
      final pending = Completer<UserCredential?>();
      final screenAuth = _ScreenAuth()..onGoogle = () => pending.future;
      await tester.pumpWidget(screen(screenAuth));
      await tester.tap(googleButton);
      await tester.pump();

      final progress = tester.getRect(find.byType(LinearProgressIndicator));
      expect(
        progress.top,
        greaterThanOrEqualTo(tester.getRect(googleButton).bottom),
      );
      expect(progress.bottom, lessThan(tester.getRect(emailField).top));
      expect(find.byType(CircularProgressIndicator), findsNothing);

      pending.completeError(
        FirebaseAuthException(code: 'network-request-failed'),
      );
      await tester.pumpAndSettle();

      final message = tester.getRect(
        find.text(strings.networkErrorCheckConnection),
      );
      expect(
        message.top,
        greaterThanOrEqualTo(tester.getRect(googleButton).bottom),
      );
      expect(message.bottom, lessThan(tester.getRect(emailField).top));
    });

    for (final provider in ['Apple', 'Google']) {
      // Answers the tapped button's sign-in when the test completes it.
      Completer<UserCredential?> waitFor(_ScreenAuth screenAuth) {
        final pending = Completer<UserCredential?>();
        if (provider == 'Apple') {
          screenAuth.onApple = () => pending.future;
        } else {
          screenAuth.onGoogle = () => pending.future;
        }
        return pending;
      }

      final button = provider == 'Apple' ? appleButton : googleButton;

      testWidgets('a failed $provider sign-in below the edge of the screen '
          'is brought into view', (tester) async {
        // The screen ends just under the Google button, as it can on an
        // iPhone held sideways: the buttons fit, the place under them does
        // not.
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(667, 200);
        final screenAuth = _ScreenAuth();
        final failing = waitFor(screenAuth);
        await tester.pumpWidget(screen(screenAuth));
        final edge = tester.getRect(googleButton).bottom + 2;
        tester.view.physicalSize = Size(667, edge);
        await tester.pump();
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.getRect(googleButton).bottom, lessThan(edge));

        await tester.tap(button);
        // The moving line never lets the screen settle, so the scroll gets
        // a fixed second instead.
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        final progress = tester.getRect(find.byType(LinearProgressIndicator));
        expect(progress.top, greaterThanOrEqualTo(0));
        expect(progress.bottom, lessThanOrEqualTo(edge));

        failing.completeError(
          FirebaseAuthException(code: 'network-request-failed'),
        );
        await tester.pumpAndSettle();
        final message = tester.getRect(
          find.text(strings.networkErrorCheckConnection),
        );
        expect(message.top, greaterThanOrEqualTo(0));
        expect(message.bottom, lessThanOrEqualTo(edge));
        expect(tester.takeException(), isNull);
      });

      testWidgets('a failed $provider sign-in that is already in view does '
          'not move the screen', (tester) async {
        // There is room under the buttons for the line and the message, and
        // the form below them still needs scrolling: nothing should move, or
        // the two buttons would slide out of view on every tap.
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(667, 200);
        final screenAuth = _ScreenAuth();
        final failing = waitFor(screenAuth);
        await tester.pumpWidget(screen(screenAuth));
        final edge = tester.getRect(googleButton).bottom + 120;
        tester.view.physicalSize = Size(667, edge);
        await tester.pump();
        final position = Scrollable.of(tester.element(appleButton)).position;
        expect(position.maxScrollExtent, greaterThan(0));
        expect(position.pixels, 0);

        await tester.tap(button);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.getRect(find.byType(LinearProgressIndicator)).bottom,
          lessThanOrEqualTo(edge),
        );
        expect(position.pixels, 0);

        failing.completeError(
          FirebaseAuthException(code: 'network-request-failed'),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.text(strings.networkErrorCheckConnection)).bottom,
          lessThanOrEqualTo(edge),
        );
        expect(position.pixels, 0);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('an e-mail sign-in after a failed Apple sign-in belongs to '
        'the form again', (tester) async {
      final pending = Completer<UserCredential>();
      final screenAuth = _ScreenAuth();
      screenAuth.onApple = () async =>
          throw FirebaseAuthException(code: 'network-request-failed');
      screenAuth.onEmail = () => pending.future;
      await tester.pumpWidget(screen(screenAuth));
      await tester.tap(appleButton);
      await tester.pumpAndSettle();
      expect(find.text(strings.networkErrorCheckConnection), findsOneWidget);

      await tester.enterText(emailField, 'driver@example.test');
      await tester.enterText(
        find.widgetWithText(TextField, strings.password),
        'not-the-password',
      );
      final submit = find.widgetWithText(FilledButton, strings.signIn);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();

      // The form's button turns, the line by the Apple and Google buttons
      // stays away and their old message is gone.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text(strings.networkErrorCheckConnection), findsNothing);

      pending.completeError(FirebaseAuthException(code: 'wrong-password'));
      await tester.pumpAndSettle();

      final message = tester.getRect(find.text(strings.authWrongPassword));
      expect(message.top, greaterThan(tester.getRect(emailField).bottom));
      expect(message.bottom, lessThanOrEqualTo(tester.getRect(submit).top));
    });

    testWidgets('"Forgot password?" after a failed Apple sign-in is answered '
        'by the form', (tester) async {
      final screenAuth = _ScreenAuth();
      screenAuth.onApple = () async =>
          throw FirebaseAuthException(code: 'network-request-failed');
      screenAuth.onReset = () async =>
          throw FirebaseAuthException(code: 'user-not-found');
      final forgot = find.widgetWithText(TextButton, strings.forgotPassword);
      final submit = find.widgetWithText(FilledButton, strings.signIn);

      Future<void> failWithApple() async {
        await tester.ensureVisible(appleButton);
        await tester.tap(appleButton);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.text(strings.networkErrorCheckConnection)).bottom,
          lessThan(tester.getRect(emailField).top),
        );
      }

      void expectByTheForm(String text) {
        expect(find.text(strings.networkErrorCheckConnection), findsNothing);
        final message = tester.getRect(find.text(text));
        expect(message.top, greaterThan(tester.getRect(emailField).bottom));
        expect(message.bottom, lessThanOrEqualTo(tester.getRect(submit).top));
      }

      await tester.pumpWidget(screen(screenAuth));

      // With no address typed in.
      await failWithApple();
      await tester.ensureVisible(forgot);
      await tester.tap(forgot);
      await tester.pumpAndSettle();
      expectByTheForm(strings.fillRequiredFields);

      // With an address the request itself fails.
      await failWithApple();
      await tester.enterText(emailField, 'driver@example.test');
      await tester.ensureVisible(forgot);
      await tester.tap(forgot);
      await tester.pumpAndSettle();
      expectByTheForm(strings.authUserNotFound);
    });

    testWidgets('shows where the keyboard focus is', (tester) async {
      await tester.pumpWidget(screen(_ScreenAuth()));
      BorderSide ring() {
        final surface = tester.widget<Material>(
          find
              .descendant(of: appleButton, matching: find.byType(Material))
              .first,
        );
        return (surface.shape! as OutlinedBorder).side;
      }

      bool hasFocus() {
        final button = tester.element(appleButton);
        var inside = false;
        FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
          element,
        ) {
          inside = element == button;
          return !inside;
        });
        return inside;
      }

      expect(ring(), BorderSide.none);

      for (var presses = 0; presses < 8 && !hasFocus(); presses++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(hasFocus(), isTrue);

      // The highlight other buttons use would show the edges of the logo
      // file, so the mark is a line around the button and outside it.
      expect(ring().style, BorderStyle.solid);
      expect(ring().width, greaterThanOrEqualTo(2));
      expect(ring().strokeAlign, BorderSide.strokeAlignOutside);
      expect(
        ring().color,
        Theme.of(tester.element(appleButton)).colorScheme.primary,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(hasFocus(), isFalse);
      expect(ring(), BorderSide.none);
    });

    testWidgets('a mistake in the form is still reported by the form', (
      tester,
    ) async {
      final screenAuth = _ScreenAuth()
        ..onApple = () async =>
            throw FirebaseAuthException(code: 'network-request-failed');
      await tester.pumpWidget(screen(screenAuth));
      await tester.tap(appleButton);
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, strings.signIn);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      // The earlier message from the Apple button is gone.
      expect(find.text(strings.networkErrorCheckConnection), findsNothing);
      final message = tester.getRect(find.text(strings.fillRequiredFields));
      expect(message.top, greaterThan(tester.getRect(emailField).bottom));
      expect(message.bottom, lessThanOrEqualTo(tester.getRect(submit).top));
    });

    testWidgets('while it waits it shows progress by the buttons and keeps '
        'Apple\'s colours', (tester) async {
      final pending = Completer<UserCredential?>();
      final screenAuth = _ScreenAuth()..onApple = () => pending.future;
      await tester.pumpWidget(screen(screenAuth));
      double opacity() => tester
          .widget<Opacity>(
            find
                .ancestor(of: appleButton, matching: find.byType(Opacity))
                .first,
          )
          .opacity;
      expect(opacity(), 1);

      await tester.tap(appleButton);
      await tester.pump();

      final progress = tester.getRect(find.byType(LinearProgressIndicator));
      expect(
        progress.top,
        greaterThanOrEqualTo(tester.getRect(googleButton).bottom),
      );
      expect(progress.bottom, lessThan(tester.getRect(emailField).top));
      // The form's own spinner belongs to the form.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      // The logo file is black or white all the way through, so the button
      // must not turn grey around it. The whole button fades instead.
      final style = tester.widget<FilledButton>(appleButton).style!;
      expect(
        style.backgroundColor?.resolve({WidgetState.disabled}),
        Colors.black,
      );
      expect(
        style.foregroundColor?.resolve({WidgetState.disabled}),
        Colors.white,
      );
      expect(
        style.overlayColor?.resolve({WidgetState.pressed}),
        Colors.transparent,
      );
      expect(opacity(), lessThan(1));

      pending.complete(null);
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(opacity(), 1);
    });

    testWidgets('where the form comes first its button shows the progress', (
      tester,
    ) async {
      final pending = Completer<UserCredential?>();
      final screenAuth = _ScreenAuth(apple: false)
        ..onGoogle = () => pending.future;
      await tester.pumpWidget(screen(screenAuth));
      await tester.ensureVisible(googleButton);
      await tester.tap(googleButton);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);

      pending.complete(null);
      await tester.pumpAndSettle();
    });

    testWidgets('the divider word is translated', (tester) async {
      await tester.pumpWidget(screen(_ScreenAuth()));

      expect(strings.orDivider, 'або');
      expect(find.text('або'), findsOneWidget);
      expect(find.text('or'), findsNothing);
    });
  });

  test('Apple\'s logo files are bundled unchanged at their three sizes', () {
    // Pixel size, byte count and a checksum (32-bit FNV-1a) of Apple's
    // medium left-aligned files. A file that was edited, compressed again or
    // put in the place of another one no longer matches.
    const files = {
      'siwa_logo_white.png': (31, 44, 665, 0xbda42553),
      '2.0x/siwa_logo_white.png': (62, 88, 1258, 0xa6b3b4f8),
      '3.0x/siwa_logo_white.png': (93, 132, 1953, 0x26db25e7),
      'siwa_logo_black.png': (31, 44, 675, 0x72637c2b),
      '2.0x/siwa_logo_black.png': (62, 88, 1311, 0x7e6e74cb),
      '3.0x/siwa_logo_black.png': (93, 132, 1977, 0x9b5711f4),
    };
    for (final MapEntry(key: name, value: expected) in files.entries) {
      final bytes = File('assets/sign_in_with_apple/$name').readAsBytesSync();
      final header = ByteData.sublistView(bytes, 16, 24);
      var checksum = 0x811c9dc5;
      for (final byte in bytes) {
        checksum = ((checksum ^ byte) * 0x01000193) & 0xffffffff;
      }
      expect(
        (header.getUint32(0), header.getUint32(4), bytes.length, checksum),
        expected,
        reason: name,
      );
    }
  });

  test('Apple\'s logo files are bundled into the iPhone app only', () {
    // The button is offered on iPhone and iPad alone, so Android and the
    // other builds leave Apple's artwork out. The folder is named once in
    // pubspec.yaml, limited to iOS, and no copy sits in a shared folder.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect('assets/sign_in_with_apple'.allMatches(pubspec), hasLength(1));
    expect(
      RegExp(
        r'^ *- path: assets/sign_in_with_apple/\r?\n +platforms: \[ios\]\r?$',
        multiLine: true,
      ).hasMatch(pubspec),
      isTrue,
    );
    expect(
      RegExp(r'^ *- assets/\r?$', multiLine: true).hasMatch(pubspec),
      isFalse,
    );
    final shared = Directory('assets/icons')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.uri.pathSegments.last.startsWith('siwa_'));
    expect(shared, isEmpty);
  });

  test('the Apple button title is translated in every language', () {
    const titles = {
      AppLanguage.english: 'Continue with Apple',
      AppLanguage.spanish: 'Continuar con Apple',
      AppLanguage.french: 'Continuer avec Apple',
      AppLanguage.russian: 'Продолжить с Apple',
      AppLanguage.ukrainian: 'Продовжити з Apple',
      AppLanguage.dari: 'ادامه با Apple',
    };
    for (final language in AppLanguage.values) {
      expect(
        AppStrings(language).continueWithApple,
        titles[language],
        reason: '$language',
      );
    }
  });

  test('the new sign-in texts exist in every language', () {
    for (final language in AppLanguage.values) {
      final strings = AppStrings(language);
      expect(strings.orDivider.trim(), isNotEmpty, reason: '$language');
      expect(
        strings.authSignInMethodUnavailable.trim(),
        isNotEmpty,
        reason: '$language',
      );
      if (language != AppLanguage.english) {
        expect(
          strings.authSignInMethodUnavailable,
          isNot(
            const AppStrings(AppLanguage.english).authSignInMethodUnavailable,
          ),
          reason: '$language',
        );
      }
    }
  });
}
