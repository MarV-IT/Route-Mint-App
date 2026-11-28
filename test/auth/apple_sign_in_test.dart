import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
  @override
  bool get supportsAppleSignIn => apple;
  @override
  bool get supportsGoogleSignIn => true;
  @override
  Future<UserCredential?> signInWithApple() => onApple!();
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
    }) => MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: AuthScreen(
        strings: strings,
        onContinueAsGuest: () {},
        onAuthenticated: onAuthenticated,
        authService: screenAuth,
      ),
    );

    final appleButton = find.widgetWithText(
      FilledButton,
      strings.continueWithApple,
    );

    testWidgets('shows the Apple button above Google where it is offered', (
      tester,
    ) async {
      await tester.pumpWidget(screen(_ScreenAuth()));
      await tester.ensureVisible(appleButton);

      expect(appleButton, findsOneWidget);
      expect(
        find.descendant(of: appleButton, matching: find.byIcon(Icons.apple)),
        findsOneWidget,
      );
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
      Color? background() => tester
          .widget<FilledButton>(appleButton)
          .style
          ?.backgroundColor
          ?.resolve({});

      await tester.pumpWidget(screen(_ScreenAuth()));
      expect(background(), Colors.black);

      await tester.pumpWidget(
        screen(_ScreenAuth(), brightness: Brightness.dark),
      );
      await tester.pumpAndSettle();
      expect(background(), Colors.white);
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
      expect(drawn.right, lessThanOrEqualTo(button.right));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the word above the buttons is translated', (tester) async {
      await tester.pumpWidget(screen(_ScreenAuth()));

      expect(strings.orDivider, 'або');
      expect(find.text('або'), findsOneWidget);
      expect(find.text('or'), findsNothing);
    });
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
