import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/core/subscription/subscription_controller.dart';
import 'package:route_mint_app/core/subscription/subscription_models.dart';
import 'package:route_mint_app/features/profile/delete_account_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../subscription/fakes.dart';

void main() {
  const uk = AppStrings(AppLanguage.ukrainian);
  const launcher = MethodChannel('plugins.flutter.io/url_launcher');
  final renewsOn = DateTime(2026, 12, 12, 10);
  late FakeGateway gateway;
  late SubscriptionController subscription;
  late List<MethodCall> launched;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AccountDataStore.resetForTesting();
    gateway = FakeGateway();
    subscription = SubscriptionController(
      gateway: gateway,
      clock: () => checkedAt,
    );
    launched = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(launcher, (call) async {
          launched.add(call);
          return true;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(launcher, null);
    subscription.dispose();
    await gateway.close();
    AccountDataStore.resetForTesting();
  });

  /// Opens the dialog for a signed-in account, the way Profile does, and
  /// returns the list its answer lands in.
  Future<List<bool?>> open(
    WidgetTester tester, {
    SubscriptionController? controller,
    AppStrings strings = uk,
    Size size = const Size(420, 900),
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final target = controller ?? subscription;
    await tester.runAsync(() async {
      await AccountDataStore.activate('A');
      await target.attach(AccountDataStore.current);
      await pumpEventQueue();
    });
    final answers = <bool?>[];
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => answers.add(
                await showDialog<bool>(
                  context: context,
                  builder: (_) => DeleteAccountDialog(
                    strings: strings,
                    subscription: target,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return answers;
  }

  /// The dialog as it was before it knew about subscriptions.
  void expectPlain(WidgetTester tester, {AppStrings strings = uk}) {
    final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(
      dialog.title,
      isA<Text>().having(
        (text) => text.data,
        'title',
        strings.deleteAccountConfirmTitle,
      ),
    );
    expect(
      dialog.content,
      isA<Text>().having(
        (text) => text.data,
        'body',
        strings.deleteAccountConfirmBody,
      ),
    );
    expect(dialog.scrollable, isFalse);
    expect(dialog.actions, hasLength(2));
    expect(find.text(strings.cancel), findsOneWidget);
    expect(find.text(strings.deleteAccountCta), findsOneWidget);
    expect(find.text(strings.manageSubscription), findsNothing);
    expect(find.textContaining('Google Play'), findsNothing);
    expect(find.textContaining('App Store'), findsNothing);
  }

  group('nothing to cancel in a store: the dialog is unchanged', () {
    testWidgets('payments are switched off', (tester) async {
      final off = SubscriptionController();
      addTearDown(off.dispose);
      await open(tester, controller: off);
      expectPlain(tester);
    });

    testWidgets('the store is on and the account has no subscription', (
      tester,
    ) async {
      await open(tester);
      expectPlain(tester);
    });

    testWidgets('the subscription is already cancelled', (tester) async {
      gateway.byUser['A'] = stateWith(expiresAt: renewsOn, willRenew: false);
      await open(tester);
      expect(subscription.isPremium, isTrue);
      expectPlain(tester);
    });

    testWidgets('the subscription has ended', (tester) async {
      gateway.byUser['A'] = stateWith(entitled: false, expiresAt: renewsOn);
      await open(tester);
      expectPlain(tester);
    });

    testWidgets('Pro was granted without a store', (tester) async {
      gateway.byUser['A'] = stateWith(
        expiresAt: null,
        period: null,
        store: SubscriptionStore.other,
      );
      await open(tester);
      expect(subscription.isPremium, isTrue);
      expectPlain(tester);
    });

    testWidgets('payments are test payments', (tester) async {
      gateway.byUser['A'] = stateWith(expiresAt: renewsOn);
      final testStore = SubscriptionController(
        gateway: gateway,
        clock: () => checkedAt,
        isTestStore: true,
      );
      addTearDown(testStore.dispose);
      await open(tester, controller: testStore);
      expect(testStore.isPremium, isTrue);
      expectPlain(tester);
    });

    testWidgets('Cancel and Delete answer as before', (tester) async {
      final answers = await open(tester);
      await tester.tap(find.text(uk.cancel));
      await tester.pumpAndSettle();
      expect(answers, [false]);
      expect(find.byType(AlertDialog), findsNothing);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(uk.deleteAccountCta));
      await tester.pumpAndSettle();
      expect(answers, [false, true]);
    });
  });

  group('a store subscription that is set to renew', () {
    testWidgets('says the store keeps charging and leads to where it is '
        'cancelled', (tester) async {
      gateway.byUser['A'] = stateWith(expiresAt: renewsOn);
      final answers = await open(tester);

      // Everything the plain dialog says is still there.
      expect(find.text(uk.deleteAccountConfirmTitle), findsOneWidget);
      expect(find.text(uk.deleteAccountConfirmBody), findsOneWidget);
      expect(
        find.text(uk.deleteAccountKeepsSubscription('Google Play')),
        findsOneWidget,
      );

      await tester.tap(find.text(uk.manageSubscription));
      await tester.pumpAndSettle();
      expect(launched.map((call) => call.arguments['url']), [
        'https://play.google.com/store/account/subscriptions'
            '?package=com.marvroute.app',
      ]);
      // Looking at the subscription decides nothing about the account.
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(answers, isEmpty);

      await tester.tap(find.text(uk.deleteAccountCta));
      await tester.pumpAndSettle();
      expect(answers, [true]);
    });

    testWidgets('a trial counts: it turns into a charge', (tester) async {
      gateway.byUser['A'] = stateWith(expiresAt: renewsOn, inTrial: true);
      await open(tester);
      expect(
        find.text(uk.deleteAccountKeepsSubscription('Google Play')),
        findsOneWidget,
      );
    });

    test('the warning is true before the first charge as well', () {
      // In a trial nothing has been charged yet, so nothing "keeps" or
      // "continues": the charge is still to come.
      expect(
        const AppStrings(
          AppLanguage.english,
        ).deleteAccountKeepsSubscription('Google Play'),
        'Deleting the account does not cancel your subscription. Google Play '
        'will still charge you until you cancel it there.',
      );
    });

    testWidgets('opens the page the store named for this customer', (
      tester,
    ) async {
      gateway.byUser['A'] = stateWith(
        expiresAt: renewsOn,
        managementUrl: Uri.parse('https://example.com/manage'),
      );
      await open(tester);
      await tester.tap(find.text(uk.manageSubscription));
      await tester.pumpAndSettle();
      expect(launched.map((call) => call.arguments['url']), [
        'https://example.com/manage',
      ]);
    });

    testWidgets('bought on an iPhone: names the App Store', (tester) async {
      gateway.byUser['A'] = stateWith(
        expiresAt: renewsOn,
        store: SubscriptionStore.appStore,
      );
      await open(tester);
      expect(
        find.text(uk.deleteAccountKeepsSubscription('App Store')),
        findsOneWidget,
      );
      expect(find.textContaining('Google Play'), findsNothing);
    });

    testWidgets('cancelled in the store with the dialog open: the warning '
        'goes away', (tester) async {
      gateway.byUser['A'] = stateWith(expiresAt: renewsOn);
      await open(tester);
      expect(find.text(uk.manageSubscription), findsOneWidget);

      await tester.runAsync(() async {
        gateway.push(stateWith(expiresAt: renewsOn, willRenew: false));
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();
      expectPlain(tester);
    });

    testWidgets('fits 320x568 at 3x text in every language', (tester) async {
      gateway.byUser['A'] = stateWith(expiresAt: renewsOn);
      for (final language in AppLanguage.values) {
        final strings = AppStrings(language);
        await open(
          tester,
          strings: strings,
          size: const Size(320, 568),
          textScaler: const TextScaler.linear(3),
        );
        expect(tester.takeException(), isNull, reason: '$language');
        expect(
          find.text(strings.deleteAccountKeepsSubscription('Google Play')),
          findsOneWidget,
          reason: '$language',
        );

        // The decision stays reachable under the longer text.
        await tester.tap(find.text(strings.deleteAccountCta));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing, reason: '$language');
        expect(tester.takeException(), isNull, reason: '$language');
      }
    });

    test('every language names the store and has its own wording', () {
      final texts = {
        for (final language in AppLanguage.values)
          AppStrings(language).deleteAccountKeepsSubscription('Google Play'),
      };
      expect(texts, hasLength(AppLanguage.values.length));
      for (final text in texts) {
        expect(text, contains('Google Play'));
      }
    });
  });
}
