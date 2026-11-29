import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart'
    show PurchasesErrorCode;
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/core/subscription/revenuecat_gateway.dart';
import 'package:route_mint_app/core/subscription/subscription_controller.dart';
import 'package:route_mint_app/core/subscription/subscription_models.dart';
import 'package:route_mint_app/features/subscription/go_pro_screen.dart';
import 'package:route_mint_app/features/subscription/subscription_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// A controller that can break in the app itself, before any store is
/// asked: what the screen then gets is not a [PurchaseFailure].
class _BreakableController extends SubscriptionController {
  _BreakableController(FakeGateway gateway)
    : super(
        gateway: gateway,
        clock: () => checkedAt,
        refreshRetryDelays: const [],
      );

  /// Thrown by every call the screen makes, for as long as it is set.
  Object? breaksWith;

  Future<T> _orBreak<T>(Future<T> Function() call) {
    final error = breaksWith;
    return error == null ? call() : Future<T>.error(error);
  }

  @override
  Future<List<SubscriptionPlan>> loadPlans() => _orBreak(super.loadPlans);

  @override
  Future<void> purchase(SubscriptionPlan plan) =>
      _orBreak(() => super.purchase(plan));

  @override
  Future<bool> restore() => _orBreak(super.restore);

  @override
  Future<void> presentOfferCodeSheet() => _orBreak(super.presentOfferCodeSheet);
}

void main() {
  const uk = AppStrings(AppLanguage.ukrainian);
  const en = AppStrings(AppLanguage.english);
  late FakeGateway gateway;
  late SubscriptionController subscription;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AccountDataStore.resetForTesting();
    gateway = FakeGateway();
    subscription = SubscriptionController(
      gateway: gateway,
      clock: () => checkedAt,
      // A second look at the store, left waiting after a payment that
      // could not be confirmed, would outlive the widget tree of a test.
      refreshRetryDelays: const [],
    );
  });

  tearDown(() async {
    subscription.dispose();
    await gateway.close();
    AccountDataStore.resetForTesting();
  });

  /// Opens the Pro screen for a signed-in account, tall enough that the
  /// whole paywall is laid out at once. [settle] is false for a screen
  /// that is still waiting for the store when it opens.
  Future<void> open(
    WidgetTester tester, {
    SubscriptionController? controller,
    AppStrings strings = uk,
    Size size = const Size(420, 2600),
    TextScaler textScaler = TextScaler.noScaling,
    bool settle = true,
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
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        ),
        home: GoProScreen(
          key: ValueKey(strings.currentLanguage),
          strings: strings,
          subscription: target,
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  /// A controller for the same store that a test can break before the
  /// store is asked. Disposed when the test ends.
  _BreakableController breakable() {
    final controller = _BreakableController(gateway);
    addTearDown(controller.dispose);
    return controller;
  }

  /// Runs [body] and returns what it wrote to the debug log. The log is
  /// put back before the test ends, which a widget test insists on.
  Future<List<String>> debugLogOf(Future<void> Function() body) async {
    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add('$message');
    try {
      await body();
    } finally {
      debugPrint = original;
    }
    return printed;
  }

  group('before payments are switched on', () {
    testWidgets('says Pro is free for now and offers nothing to buy', (
      tester,
    ) async {
      final off = SubscriptionController();
      addTearDown(off.dispose);
      await open(tester, controller: off);

      expect(find.text(uk.proFreeNowTitle), findsOneWidget);
      expect(find.text(uk.proFreeNowBody), findsOneWidget);
      expect(find.text(uk.proReportExport), findsOneWidget);
      // Nothing is locked, nothing is sold, and nobody is invited to buy.
      expect(find.byIcon(Icons.lock_outline), findsNothing);
      expect(find.text(uk.goPro), findsNothing);
      expect(find.text(uk.unlockProTitle), findsNothing);
      expect(find.text(uk.restorePurchase), findsNothing);
      expect(find.text(uk.subscribeNow), findsNothing);
    });

    testWidgets('fits 320x568 at 3x text in every language', (tester) async {
      for (final language in AppLanguage.values) {
        final off = SubscriptionController();
        final strings = AppStrings(language);
        await open(
          tester,
          controller: off,
          strings: strings,
          size: const Size(320, 568),
          textScaler: const TextScaler.linear(3),
        );
        expect(tester.takeException(), isNull, reason: '$language');
        expect(find.text(strings.proFreeNowTitle), findsOneWidget);
        off.dispose();
      }
    });
  });

  group('paywall', () {
    testWidgets('test payments are labelled and never claim store billing', (
      tester,
    ) async {
      final testStore = SubscriptionController(
        gateway: gateway,
        clock: () => checkedAt,
        isTestStore: true,
      );
      addTearDown(testStore.dispose);
      await open(tester, controller: testStore);
      expect(find.text(uk.testPaymentsNotice), findsNWidgets(2));
      expect(find.textContaining('Google Play'), findsNothing);
      gateway.push(activeAnnual);
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      expect(find.text(uk.proActive), findsOneWidget);
      expect(find.text(uk.testPaymentsNotice), findsOneWidget);
      expect(find.text(uk.manageSubscription), findsNothing);
    });
    testWidgets('shows what Pro includes, both prices with their period, the '
        'trial, the renewal terms and the required links', (tester) async {
      await open(tester);

      // What is included, in short.
      for (final benefit in [
        uk.proReportExport,
        uk.proCloudBackup,
        uk.proAutoDetection,
        uk.proFuelSummaries,
        uk.proMonthlyCloseChecklist,
        uk.proMaintenanceReminders,
      ]) {
        expect(find.text(benefit), findsOneWidget, reason: benefit);
      }

      // Prices straight from the store, each with its period.
      expect(find.text(r'$39.99 / рік'), findsOneWidget);
      expect(find.text(r'$3.33 на місяць'), findsOneWidget);
      expect(find.text('Економія 33%'), findsOneWidget);
      expect(find.text(r'$4.99 / місяць'), findsOneWidget);
      expect(find.text('Безкоштовний період: 7 днів'), findsOneWidget);

      // The yearly plan is preselected, and it comes with a trial.
      expect(find.text(uk.startFreeTrial), findsOneWidget);
      final terms = find.textContaining(
        r'7 днів безкоштовно, потім $39.99 на рік',
      );
      expect(terms, findsOneWidget);
      final termsText = tester.widget<Text>(terms).data!;
      expect(termsText, contains('списується автоматично'));
      expect(termsText, contains('поновлюється автоматично'));
      expect(termsText, contains('Google Play'));
      expect(termsText, contains('24 години'));

      expect(find.text(uk.restorePurchase), findsOneWidget);
      expect(find.text(uk.termsOfService), findsOneWidget);
      expect(find.text(uk.privacyPolicy), findsOneWidget);
    });

    testWidgets('with a trial the terms say in one sentence what is free and '
        'what is charged after it', (tester) async {
      await open(tester, strings: en);

      final terms = tester
          .widget<Text>(find.textContaining('7 days free'))
          .data!;
      expect(
        terms,
        startsWith(
          r'7 days free, then $39.99 per year, charged automatically unless '
          'you cancel before the trial ends. ',
        ),
      );
      // Neither the trial nor the price is said a second time.
      expect('7 days'.allMatches(terms), hasLength(1));
      expect(r'$39.99'.allMatches(terms), hasLength(1));
      expect(terms, isNot(contains('Free trial')));
      expect(terms, contains('renews automatically every year'));
      expect(terms, endsWith(en.cancelAnytimeIn('Google Play')));
    });

    testWidgets('the trial sentence follows the plan that is selected', (
      tester,
    ) async {
      gateway.offered = const [
        annualPlan,
        SubscriptionPlan(
          id: r'$rc_monthly',
          period: PlanPeriod.monthly,
          priceText: '4,99 €',
          price: 4.99,
          currencyCode: 'EUR',
          trial: FreeTrial(2, TrialUnit.week),
        ),
      ];
      await open(tester, strings: en);
      await tester.tap(find.text('4,99 € / month'));
      await tester.pump();

      final terms = tester
          .widget<Text>(find.textContaining('2 weeks free'))
          .data!;
      expect(
        terms,
        startsWith(
          '2 weeks free, then 4,99 € per month, charged automatically unless '
          'you cancel before the trial ends. ',
        ),
      );
      expect(terms, contains('renews automatically every month'));
      expect(find.textContaining('7 days free'), findsNothing);
    });

    testWidgets('the price is the largest text on a plan', (tester) async {
      await open(tester);
      double size(String text) =>
          tester.widget<Text>(find.text(text)).style!.fontSize!;

      expect(size(r'$39.99 / рік'), greaterThan(size(uk.planAnnual)));
      expect(size(r'$39.99 / рік'), greaterThan(size(r'$3.33 на місяць')));
    });

    testWidgets('choosing the monthly plan changes the button and the terms', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text(r'$4.99 / місяць'));
      await tester.pump();

      // No trial on this plan, so no promise of one: the terms are only the
      // price with its renewal, and how to cancel.
      expect(find.text(uk.subscribeNow), findsOneWidget);
      expect(find.text(uk.startFreeTrial), findsNothing);
      expect(
        find.text(
          '${uk.subscriptionRenewsMonthly(r'$4.99')} '
          '${uk.cancelAnytimeIn('Google Play')}',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('безкоштовно, потім'), findsNothing);
    });

    testWidgets('on iPhone the terms name the App Store', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await open(tester);
      final terms = tester
          .widget<Text>(find.textContaining(r'потім $39.99 на рік'))
          .data!;
      debugDefaultTargetPlatformOverride = null;

      expect(terms, contains('App Store'));
      expect(terms, isNot(contains('Google Play')));
    });

    testWidgets('a store with one plan shows it without a saving badge', (
      tester,
    ) async {
      gateway.offered = const [monthlyPlan];
      await open(tester);

      expect(find.text(r'$4.99 / місяць'), findsOneWidget);
      expect(find.textContaining('Економія'), findsNothing);
      expect(find.text(uk.subscribeNow), findsOneWidget);
    });

    testWidgets('plans that fail to load can be retried', (tester) async {
      gateway.plansFailure = const PurchaseFailure(PurchaseFailureKind.network);
      await open(tester);

      expect(find.text(uk.plansLoadFailed), findsOneWidget);
      expect(find.text(uk.startFreeTrial), findsNothing);
      // Restore and the documents stay reachable.
      expect(find.text(uk.restorePurchase), findsOneWidget);

      gateway.plansFailure = null;
      await tester.tap(find.text(uk.retry));
      await tester.pumpAndSettle();
      expect(find.text(r'$39.99 / рік'), findsOneWidget);
    });

    testWidgets('plans that fail to load with an error that does not come '
        'from the store can be retried too', (tester) async {
      final broken = breakable()..breaksWith = StateError('not the store');
      await open(tester, controller: broken);

      expect(tester.takeException(), isNull);
      // Not left waiting for an answer that will never come.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(uk.plansLoadFailed), findsOneWidget);

      broken.breaksWith = null;
      await tester.tap(find.text(uk.retry));
      await tester.pumpAndSettle();
      expect(find.text(r'$39.99 / рік'), findsOneWidget);
    });

    testWidgets('a store with nothing on sale says so', (tester) async {
      gateway.offered = const [];
      await open(tester);
      expect(find.text(uk.plansUnavailable), findsOneWidget);
      expect(find.text(uk.subscribeNow), findsNothing);
    });

    test('in every language a trial is said once, with its length and the '
        'price after it, and a plan without one reads as before', () {
      const monthlyWithTrial = SubscriptionPlan(
        id: r'$rc_monthly',
        period: PlanPeriod.monthly,
        priceText: r'$4.99',
        price: 4.99,
        currencyCode: 'USD',
        trial: FreeTrial(1, TrialUnit.month),
      );
      for (final language in AppLanguage.values) {
        final s = AppStrings(language);

        final yearly = purchaseTerms(annualPlan, 'Google Play', s);
        expect(
          yearly,
          '${s.trialThenYearly(s.trialDays(7), r'$39.99')} '
          '${s.subscriptionRenewsEveryYear} '
          '${s.cancelAnytimeIn('Google Play')}',
          reason: '$language',
        );
        expect(s.trialDays(7).allMatches(yearly), hasLength(1));
        expect(r'$39.99'.allMatches(yearly), hasLength(1));

        final monthly = purchaseTerms(monthlyWithTrial, 'App Store', s);
        expect(
          monthly,
          '${s.trialThenMonthly(s.trialMonths(1), r'$4.99')} '
          '${s.subscriptionRenewsEveryMonth} '
          '${s.cancelAnytimeIn('App Store')}',
          reason: '$language',
        );
        expect(r'$4.99'.allMatches(monthly), hasLength(1));

        expect(
          purchaseTerms(monthlyPlan, 'Google Play', s),
          '${s.subscriptionRenewsMonthly(r'$4.99')} '
          '${s.cancelAnytimeIn('Google Play')}',
          reason: '$language',
        );
      }
    });
  });

  group('buying', () {
    testWidgets('Pro is on at once and the screen shows the subscription', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text(uk.startFreeTrial));
      await tester.pumpAndSettle();

      expect(gateway.calls, contains(r'purchase:$rc_annual'));
      expect(subscription.isPremium, isTrue);
      expect(find.text(uk.proActivated), findsOneWidget);
      expect(find.text(uk.proActive), findsOneWidget);
      expect(find.text(uk.proPlanAnnual), findsOneWidget);
      expect(find.text('Поновиться 2027-11-12'), findsOneWidget);
      expect(find.text(uk.manageSubscription), findsOneWidget);
      // Nothing left to buy or restore.
      expect(find.text(uk.startFreeTrial), findsNothing);
      expect(find.text(uk.restorePurchase), findsNothing);
    });

    testWidgets('buys the plan that is selected', (tester) async {
      await open(tester);
      await tester.tap(find.text(r'$4.99 / місяць'));
      await tester.pump();
      await tester.tap(find.text(uk.subscribeNow));
      await tester.pumpAndSettle();

      expect(gateway.calls, contains(r'purchase:$rc_monthly'));
    });

    testWidgets('while the store is busy nothing else can be started', (
      tester,
    ) async {
      gateway.purchaseGate = Completer<void>();
      await open(tester);
      await tester.tap(find.text(uk.startFreeTrial));
      await tester.pump();

      FilledButton buy() =>
          tester.widget<FilledButton>(find.byType(FilledButton).last);
      expect(buy().onPressed, isNull);
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, uk.restorePurchase),
            )
            .onPressed,
        isNull,
      );
      // A second tap, or switching plan mid-purchase, does nothing.
      await tester.tap(find.text(r'$4.99 / місяць'), warnIfMissed: false);
      await tester.pump();
      expect(
        gateway.calls.where((call) => call.startsWith('purchase')),
        hasLength(1),
      );

      gateway.purchaseGate!.complete();
      await tester.pumpAndSettle();
      expect(subscription.isPremium, isTrue);
    });

    testWidgets('closing the payment sheet is not an error', (tester) async {
      gateway.purchaseFailure = const PurchaseFailure(
        PurchaseFailureKind.cancelled,
      );
      await open(tester);
      await tester.tap(find.text(uk.startFreeTrial));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(subscription.isPremium, isFalse);
      // The paywall is still there and usable.
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed,
        isNotNull,
      );
    });

    for (final (kind, message) in [
      (PurchaseFailureKind.pending, uk.purchasePending),
      (PurchaseFailureKind.unconfirmed, uk.purchaseUnconfirmed),
      (PurchaseFailureKind.network, uk.networkErrorCheckConnection),
      (PurchaseFailureKind.notAllowed, uk.purchaseNotAllowed),
      (PurchaseFailureKind.alreadyOwned, uk.purchaseAlreadyOwned),
      (PurchaseFailureKind.store, uk.purchaseFailed),
      (PurchaseFailureKind.unknown, uk.purchaseFailed),
    ]) {
      testWidgets('${kind.name}: says what happened and leaves Pro off', (
        tester,
      ) async {
        gateway.purchaseFailure = PurchaseFailure(kind);
        await open(tester);
        await tester.tap(find.text(uk.startFreeTrial));
        await tester.pumpAndSettle();

        expect(find.text(message), findsOneWidget);
        expect(subscription.isPremium, isFalse);
        expect(find.text(uk.startFreeTrial), findsOneWidget);
      });
    }

    testWidgets('an error that does not come from the store is reported '
        'too: nothing was paid, so it asks to try again', (tester) async {
      final broken = breakable();
      await open(tester, controller: broken);
      broken.breaksWith = StateError('not the store');

      final printed = await debugLogOf(() async {
        await tester.tap(find.text(uk.startFreeTrial));
        await tester.pumpAndSettle();
      });

      expect(tester.takeException(), isNull);
      expect(find.text(uk.purchaseFailed), findsOneWidget);
      // The store was never asked, so there is no payment to protect.
      expect(
        gateway.calls.where((call) => call.startsWith('purchase')),
        isEmpty,
      );
      expect(broken.isPremium, isFalse);
      // The paywall is usable again.
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed,
        isNotNull,
      );
      expect(
        printed,
        contains(
          startsWith(
            '[GoPro] purchase failed: unexpected StateError: '
            'Bad state: not the store',
          ),
        ),
      );
    });

    testWidgets('the debug log of a failed purchase carries the reason the '
        'store gave, and the customer sees only the usual words', (
      tester,
    ) async {
      gateway.purchaseFailure = failureFromPlatformException(
        PlatformException(
          code: '${PurchasesErrorCode.storeProblemError.index}',
          message: 'There was a problem with the App Store.',
          details: const <Object?, Object?>{
            'readableErrorCode': 'STORE_PROBLEM',
            'underlyingErrorMessage':
                'The operation couldn’t be completed. '
                '(AMSErrorDomain error 100.)',
            'storeError': <Object?, Object?>{
              'code': 100,
              'domain': 'AMSErrorDomain',
              'message': 'Authentication Failed',
            },
            'userCancelled': false,
          },
        ),
        confirmsPurchase: true,
      );
      await open(tester);

      final printed = await debugLogOf(() async {
        await tester.tap(find.text(uk.startFreeTrial));
        await tester.pumpAndSettle();
      });

      final line = printed.singleWhere(
        (line) => line.startsWith('[GoPro] purchase failed:'),
      );
      expect(line, contains('storeProblemError'));
      expect(line, contains('store: AMSErrorDomain 100 Authentication Failed'));
      expect(find.text(uk.purchaseFailed), findsOneWidget);
      expect(find.textContaining('AMSErrorDomain'), findsNothing);
    });

    testWidgets('a payment the store took but could not confirm turns Pro on '
        'by itself, without a second purchase', (tester) async {
      gateway.purchaseFailure = const PurchaseFailure(
        PurchaseFailureKind.unconfirmed,
      );
      await open(tester);
      // The store has the payment although the purchase call failed, and
      // the store SDK still remembers the customer without Pro.
      gateway
        ..byUser['A'] = activeAnnual
        ..cached = SubscriptionState.none;
      await tester.tap(find.text(uk.startFreeTrial));
      await tester.pumpAndSettle();

      expect(find.text(uk.purchaseUnconfirmed), findsOneWidget);
      expect(find.text(uk.proActive), findsOneWidget);
      expect(
        gateway.calls.where((call) => call.startsWith('purchase')),
        hasLength(1),
      );
    });

    test('in every language an unconfirmed payment points to Restore '
        'purchase and never asks to try again', () {
      for (final language in AppLanguage.values) {
        final s = AppStrings(language);
        expect(
          s.purchaseUnconfirmed,
          contains(s.restorePurchase),
          reason: '$language',
        );
        // How the plain failure ends: "Try again."
        final tryAgain = s.purchaseFailed.split('. ').last;
        expect(tryAgain, isNot(s.purchaseFailed), reason: '$language');
        expect(
          s.purchaseUnconfirmed,
          isNot(contains(tryAgain)),
          reason: '$language',
        );
      }
    });

    testWidgets('a pending purchase switches the screen over when the store '
        'approves it', (tester) async {
      gateway.purchaseFailure = const PurchaseFailure(
        PurchaseFailureKind.pending,
      );
      await open(tester);
      await tester.tap(find.text(uk.startFreeTrial));
      await tester.pumpAndSettle();
      expect(find.text(uk.proActive), findsNothing);

      // Approved later, with the screen still open.
      await tester.runAsync(() async {
        gateway.push(activeAnnual);
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();
      expect(find.text(uk.proActive), findsOneWidget);
    });
  });

  group('restoring', () {
    testWidgets('an earlier purchase turns Pro on', (tester) async {
      gateway.restored = activeAnnual;
      await open(tester);
      await tester.tap(find.text(uk.restorePurchase));
      await tester.pumpAndSettle();

      expect(find.text(uk.purchaseRestored), findsOneWidget);
      expect(find.text(uk.proActive), findsOneWidget);
    });

    testWidgets('nothing to restore is said plainly', (tester) async {
      await open(tester);
      await tester.tap(find.text(uk.restorePurchase));
      await tester.pumpAndSettle();

      expect(find.text(uk.nothingToRestore), findsOneWidget);
      expect(find.text(uk.startFreeTrial), findsOneWidget);
    });

    testWidgets('no connection is reported as such', (tester) async {
      gateway.restoreFailure = const PurchaseFailure(
        PurchaseFailureKind.network,
      );
      await open(tester);
      await tester.tap(find.text(uk.restorePurchase));
      await tester.pumpAndSettle();
      expect(find.text(uk.networkErrorCheckConnection), findsOneWidget);
    });

    testWidgets('purchases that could not be checked are not called '
        'unavailable, and no payment is spoken of', (tester) async {
      gateway.restoreFailure = const PurchaseFailure(
        PurchaseFailureKind.unconfirmed,
      );
      await open(tester);
      await tester.tap(find.text(uk.restorePurchase));
      await tester.pumpAndSettle();

      expect(find.text(uk.restoreUnconfirmed), findsOneWidget);
      expect(find.text(uk.plansUnavailable), findsNothing);
      // Nothing was just paid: that is the wording of a purchase.
      expect(find.text(uk.purchaseUnconfirmed), findsNothing);
      expect(find.text(uk.startFreeTrial), findsOneWidget);
    });

    test('in every language a restore that could not be checked has its '
        'own words and names the Restore purchase button', () {
      for (final language in AppLanguage.values) {
        final s = AppStrings(language);
        expect(
          s.restoreUnconfirmed,
          contains(s.restorePurchase),
          reason: '$language',
        );
        expect(
          s.restoreUnconfirmed,
          isNot(s.purchaseUnconfirmed),
          reason: '$language',
        );
      }
    });

    testWidgets('any other store problem asks to try later', (tester) async {
      gateway.restoreFailure = const PurchaseFailure(PurchaseFailureKind.store);
      await open(tester);
      await tester.tap(find.text(uk.restorePurchase));
      await tester.pumpAndSettle();
      expect(find.text(uk.plansUnavailable), findsOneWidget);
    });

    testWidgets('an error that does not come from the store asks to try '
        'later as well', (tester) async {
      final broken = breakable();
      await open(tester, controller: broken);
      broken.breaksWith = StateError('not the store');
      await tester.tap(find.text(uk.restorePurchase));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(uk.plansUnavailable), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, uk.restorePurchase),
            )
            .onPressed,
        isNotNull,
      );
    });
  });

  group('with Pro', () {
    final end = DateTime(2026, 12, 12, 10);

    testWidgets('a cancelled subscription shows how long Pro stays', (
      tester,
    ) async {
      gateway.byUser['A'] = stateWith(expiresAt: end, willRenew: false);
      await open(tester);

      expect(find.text(uk.proActive), findsOneWidget);
      expect(find.text(uk.proPlanMonthly), findsOneWidget);
      expect(find.text('Скасовано. Pro діє до 2026-12-12'), findsOneWidget);
      expect(find.text(uk.manageSubscription), findsOneWidget);
      expect(find.text(uk.termsOfService), findsOneWidget);
      // The store is not asked for plans nobody needs.
      expect(gateway.calls, isNot(contains('plans')));
    });

    testWidgets('a trial shows when it ends', (tester) async {
      gateway.byUser['A'] = stateWith(expiresAt: end, inTrial: true);
      await open(tester);
      expect(find.text('Безкоштовний період до 2026-12-12'), findsOneWidget);
    });

    testWidgets('a payment problem is called out', (tester) async {
      gateway.byUser['A'] = stateWith(expiresAt: end, hasBillingIssue: true);
      await open(tester);
      expect(find.text(uk.proBillingIssue), findsOneWidget);
    });

    testWidgets('bought on the other platform: says where to manage it', (
      tester,
    ) async {
      // Bought on an iPhone, opened on Android.
      gateway.byUser['A'] = stateWith(
        expiresAt: end,
        store: SubscriptionStore.appStore,
      );
      await open(tester);
      expect(find.text(uk.boughtInStore('App Store')), findsOneWidget);
      expect(find.text(uk.manageSubscription), findsOneWidget);
    });

    testWidgets('granted without a store: nothing to manage', (tester) async {
      gateway.byUser['A'] = stateWith(
        expiresAt: null,
        period: null,
        store: SubscriptionStore.other,
      );
      await open(tester);
      expect(find.text(uk.proActive), findsOneWidget);
      expect(find.text(uk.manageSubscription), findsNothing);
    });

    testWidgets('when Pro ends with the screen open, the plans come back', (
      tester,
    ) async {
      gateway.byUser['A'] = stateWith(expiresAt: end);
      await open(tester);
      expect(find.text(uk.proActive), findsOneWidget);

      await tester.runAsync(() async {
        gateway.push(
          stateWith(entitled: false, expiresAt: end, willRenew: false),
        );
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();

      expect(find.text(uk.proActive), findsNothing);
      expect(find.text(r'$39.99 / рік'), findsOneWidget);
    });

    testWidgets('when Pro bought on this screen ends with it still open, the '
        'store is asked again and a used trial is not offered twice', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text(uk.startFreeTrial));
      await tester.pumpAndSettle();
      expect(find.text(uk.proActive), findsOneWidget);

      // The store gives the trial once, and this customer has had it.
      gateway.offered = const [
        SubscriptionPlan(
          id: r'$rc_annual',
          period: PlanPeriod.annual,
          priceText: r'$39.99',
          price: 39.99,
          currencyCode: 'USD',
          monthlyPriceText: r'$3.33',
        ),
        monthlyPlan,
      ];
      await tester.runAsync(() async {
        gateway.push(
          stateWith(entitled: false, expiresAt: end, willRenew: false),
        );
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();

      expect(find.text(uk.proActive), findsNothing);
      expect(find.text(r'$39.99 / рік'), findsOneWidget);
      expect(find.text(uk.subscribeNow), findsOneWidget);
      expect(find.text(uk.startFreeTrial), findsNothing);
      expect(find.textContaining('Безкоштовний період'), findsNothing);
      expect(find.textContaining('безкоштовно, потім'), findsNothing);
      expect(gateway.calls.where((call) => call == 'plans'), hasLength(2));
    });

    testWidgets('plans that arrive when Pro is already on are not kept for '
        'the day Pro ends', (tester) async {
      // Pro is with the account, but the store answers only after the
      // screen has opened and asked for the plans.
      gateway.byUser['A'] = stateWith(expiresAt: end);
      gateway.connectGate = Completer<void>();
      await open(tester, settle: false);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(gateway.calls, isNot(contains('plans')));

      await tester.runAsync(() async {
        gateway.connectGate!.complete();
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();
      expect(find.text(uk.proActive), findsOneWidget);
      expect(gateway.calls.where((call) => call == 'plans'), hasLength(1));

      // The store gives the trial once, and by now it has been used.
      gateway.offered = const [
        SubscriptionPlan(
          id: r'$rc_annual',
          period: PlanPeriod.annual,
          priceText: r'$39.99',
          price: 39.99,
          currencyCode: 'USD',
          monthlyPriceText: r'$3.33',
        ),
        monthlyPlan,
      ];
      await tester.runAsync(() async {
        gateway.push(
          stateWith(entitled: false, expiresAt: end, willRenew: false),
        );
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();

      expect(find.text(uk.proActive), findsNothing);
      expect(find.text(uk.subscribeNow), findsOneWidget);
      expect(find.text(uk.startFreeTrial), findsNothing);
      expect(gateway.calls.where((call) => call == 'plans'), hasLength(2));
    });
  });

  group('Pro bought as a guest before signing in', () {
    /// Buys as a guest with [controller]; the screen is opened afterwards
    /// for an account the store keeps that purchase apart from.
    Future<void> buyAsGuest(SubscriptionController controller) async {
      await AccountDataStore.activate(null);
      await controller.attach(AccountDataStore.current);
      await pumpEventQueue();
      await controller.purchase(annualPlan);
    }

    Finder restoreInPointer(AppStrings s) =>
        find.widgetWithText(FilledButton, s.restorePurchase);

    testWidgets('the paywall says where the purchase is, and Restore '
        'purchase brings it to the account', (tester) async {
      await tester.runAsync(() => buyAsGuest(subscription));
      expect(subscription.isPremium, isTrue);

      await open(tester);

      expect(subscription.isPremium, isFalse);
      expect(find.text(uk.proBoughtBeforeSignIn), findsOneWidget);
      // Above everything that invites a new purchase.
      expect(
        tester.getTopLeft(find.text(uk.proBoughtBeforeSignIn)).dy,
        lessThan(tester.getTopLeft(find.text(uk.unlockProTitle)).dy),
      );

      gateway.restored = activeAnnual;
      await tester.tap(restoreInPointer(uk));
      await tester.pumpAndSettle();

      expect(gateway.calls.where((call) => call == 'restore'), hasLength(1));
      expect(find.text(uk.purchaseRestored), findsOneWidget);
      expect(find.text(uk.proActive), findsOneWidget);
      expect(find.text(uk.proBoughtBeforeSignIn), findsNothing);
    });

    testWidgets('a restore that finds nothing says so and takes the pointer '
        'away', (tester) async {
      await tester.runAsync(() => buyAsGuest(subscription));
      await open(tester);

      await tester.tap(restoreInPointer(uk));
      await tester.pumpAndSettle();

      expect(find.text(uk.nothingToRestore), findsOneWidget);
      expect(find.text(uk.proBoughtBeforeSignIn), findsNothing);
      expect(find.text(uk.startFreeTrial), findsOneWidget);
    });

    testWidgets('an account that simply has no Pro sees no pointer', (
      tester,
    ) async {
      await open(tester);
      expect(find.text(uk.proBoughtBeforeSignIn), findsNothing);
      expect(restoreInPointer(uk), findsNothing);
    });

    test('in every language the pointer names the Restore purchase '
        'button', () {
      for (final language in AppLanguage.values) {
        final s = AppStrings(language);
        expect(
          s.proBoughtBeforeSignIn,
          contains(s.restorePurchase),
          reason: '$language',
        );
      }
    });

    testWidgets('the pointer fits 320x568 at 3x text in every language', (
      tester,
    ) async {
      for (final language in AppLanguage.values) {
        SharedPreferences.setMockInitialValues({});
        final strings = AppStrings(language);
        late FakeGateway store;
        late SubscriptionController controller;
        await tester.runAsync(() async {
          store = FakeGateway();
          controller = SubscriptionController(
            gateway: store,
            clock: () => checkedAt,
            refreshRetryDelays: const [],
          );
          await buyAsGuest(controller);
        });
        await open(
          tester,
          controller: controller,
          strings: strings,
          size: const Size(320, 568),
          textScaler: const TextScaler.linear(3),
        );
        expect(tester.takeException(), isNull, reason: '$language');
        expect(
          find.text(strings.proBoughtBeforeSignIn),
          findsOneWidget,
          reason: '$language',
        );

        // The button under the text can be reached, and works.
        final restore = restoreInPointer(strings);
        await tester.scrollUntilVisible(
          restore,
          200,
          scrollable: find.byType(Scrollable).first,
          maxScrolls: 200,
        );
        await tester.ensureVisible(restore);
        await tester.pumpAndSettle();
        store.restored = activeAnnual;
        await tester.tap(restore);
        await tester.pumpAndSettle();
        expect(controller.isPremium, isTrue, reason: '$language');
        expect(tester.takeException(), isNull, reason: '$language');

        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
        await store.close();
        AccountDataStore.resetForTesting();
      }
    });
  });

  group('promo codes', () {
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    late List<MethodCall> launched;

    /// Whether the device finds something to open a link with.
    late bool opens;

    setUp(() {
      launched = [];
      opens = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(launcher, (call) async {
            launched.add(call);
            return opens;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(launcher, null);
    });

    /// Types a code and leaves for Google Play with it.
    Future<void> leaveForGooglePlay(WidgetTester tester) async {
      await tester.tap(find.text(uk.havePromoCode));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'MARVFREE');
      await tester.pump();
      await tester.tap(find.text(uk.redeemInGooglePlay));
      await tester.pumpAndSettle();
    }

    /// The app goes to the background and comes to the front again.
    Future<void> comeBack(WidgetTester tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    Iterable<String> restores() =>
        gateway.calls.where((call) => call == 'restore');

    testWidgets('Android: the code is handed to Google Play to redeem', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text(uk.havePromoCode));
      await tester.pumpAndSettle();

      // Says plainly what a code gives before asking for it, and what to
      // do afterwards: Google Play does not bring the user back.
      expect(find.text(uk.promoCodeBody), findsOneWidget);
      expect(find.text(uk.promoCodeAfterRedeem), findsOneWidget);
      expect(find.text(uk.promoCodeAlternative), findsOneWidget);
      // "If the code is not accepted there" means Google Play, so it comes
      // before the line about being back in the app.
      expect(
        tester.getTopLeft(find.text(uk.promoCodeAlternative)).dy,
        lessThan(tester.getTopLeft(find.text(uk.promoCodeAfterRedeem)).dy),
      );
      FilledButton redeem() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, uk.redeemInGooglePlay),
      );
      expect(redeem().onPressed, isNull);

      await tester.enterText(find.byType(TextField), '  MARVFREE ');
      await tester.pump();
      expect(redeem().onPressed, isNotNull);
      await tester.tap(find.text(uk.redeemInGooglePlay));
      await tester.pumpAndSettle();

      expect(launched.map((call) => call.arguments['url']), [
        'https://play.google.com/redeem?code=MARVFREE',
      ]);
      expect(find.byType(AlertDialog), findsNothing);
      // The store call for iOS offer codes is not used here.
      expect(gateway.calls, isNot(contains('offerCode')));
    });

    testWidgets('Android: closing the dialog opens nothing', (tester) async {
      await open(tester);
      await tester.tap(find.text(uk.havePromoCode));
      await tester.pumpAndSettle();
      await tester.tap(find.text(uk.close));
      await tester.pumpAndSettle();

      expect(launched, isEmpty);
      expect(find.text(uk.startFreeTrial), findsOneWidget);

      // No code went to Google Play, so there is nothing to look for.
      await comeBack(tester);
      expect(restores(), isEmpty);
    });

    testWidgets('Android: back from Google Play, what the code started is '
        'found without a tap', (tester) async {
      await open(tester);
      await leaveForGooglePlay(tester);
      expect(restores(), isEmpty);

      gateway.restored = activeAnnual;
      await comeBack(tester);

      expect(restores(), hasLength(1));
      expect(find.text(uk.purchaseRestored), findsOneWidget);
      expect(find.text(uk.proActive), findsOneWidget);
    });

    testWidgets('Android: back without a subscription nothing is said, and '
        'the store is asked only once', (tester) async {
      await open(tester);
      await leaveForGooglePlay(tester);
      await comeBack(tester);

      expect(restores(), hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
      // The paywall is as it was, Restore purchase included.
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, uk.restorePurchase),
            )
            .onPressed,
        isNotNull,
      );

      // A later return to the app is an ordinary one.
      await comeBack(tester);
      expect(restores(), hasLength(1));
    });

    testWidgets('Android: a look at the store that fails after the return '
        'stays silent', (tester) async {
      gateway.restoreFailure = const PurchaseFailure(
        PurchaseFailureKind.network,
      );
      await open(tester);
      await leaveForGooglePlay(tester);
      await comeBack(tester);

      expect(restores(), hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed,
        isNotNull,
      );
    });

    testWidgets('Android: an error that does not come from the store, in '
        'the look after the return, stays silent too', (tester) async {
      final broken = breakable();
      await open(tester, controller: broken);
      await leaveForGooglePlay(tester);
      broken.breaksWith = StateError('not the store');
      await comeBack(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed,
        isNotNull,
      );
    });

    testWidgets('Android: when Google Play does not open, that is said and '
        'nothing is looked for on the next return', (tester) async {
      opens = false;
      // A subscription the store account already holds must stay untouched.
      gateway.restored = activeAnnual;
      await open(tester);
      await leaveForGooglePlay(tester);
      expect(find.textContaining(uk.couldNotOpenLink), findsOneWidget);

      await comeBack(tester);

      expect(restores(), isEmpty);
      expect(subscription.isPremium, isFalse);
      expect(find.text(uk.purchaseRestored), findsNothing);
    });

    testWidgets('Android: losing focus without leaving the app is not a '
        'return from Google Play', (tester) async {
      gateway.restored = activeAnnual;
      await open(tester);
      await leaveForGooglePlay(tester);

      // An "open with" list was shown over the app and closed again.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(restores(), isEmpty);

      // The next return is an ordinary one.
      await comeBack(tester);
      expect(restores(), isEmpty);
      expect(subscription.isPremium, isFalse);
    });

    test('in every language the dialog names the Restore purchase button', () {
      for (final language in AppLanguage.values) {
        final s = AppStrings(language);
        expect(
          s.promoCodeAfterRedeem,
          contains(s.restorePurchase),
          reason: '$language',
        );
      }
    });

    testWidgets('Android: the dialog fits 320x568 at 3x text in every '
        'language', (tester) async {
      for (final language in AppLanguage.values) {
        SharedPreferences.setMockInitialValues({});
        final strings = AppStrings(language);
        late FakeGateway store;
        late SubscriptionController controller;
        await tester.runAsync(() async {
          store = FakeGateway();
          controller = SubscriptionController(
            gateway: store,
            clock: () => checkedAt,
          );
        });
        await open(
          tester,
          controller: controller,
          strings: strings,
          size: const Size(320, 568),
          textScaler: const TextScaler.linear(3),
        );
        final link = find.text(strings.havePromoCode);
        await tester.scrollUntilVisible(
          link,
          300,
          scrollable: find.byType(Scrollable).first,
          maxScrolls: 200,
        );
        // Scrolling stops as soon as the link shows; bring all of it up.
        await tester.ensureVisible(link);
        await tester.pumpAndSettle();
        await tester.tap(link);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull, reason: '$language');
        expect(find.text(strings.promoCodeAfterRedeem), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
        await store.close();
        AccountDataStore.resetForTesting();
      }
    });

    testWidgets('iPhone: opens the App Store sheet for offer codes', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await open(tester);
      await tester.tap(find.text(uk.havePromoCode));
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = null;

      expect(gateway.calls, contains('offerCode'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(launched, isEmpty);
    });

    testWidgets('iPhone: a store problem is reported, not swallowed', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      gateway.offerCodeFailure = const PurchaseFailure(
        PurchaseFailureKind.network,
      );
      await open(tester);
      await tester.tap(find.text(uk.havePromoCode));
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = null;

      expect(find.text(uk.networkErrorCheckConnection), findsOneWidget);
    });

    testWidgets('iPhone: an error that does not come from the store is '
        'reported as well', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final broken = breakable();
      await open(tester, controller: broken);
      broken.breaksWith = StateError('not the store');
      await tester.tap(find.text(uk.havePromoCode));
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = null;

      expect(tester.takeException(), isNull);
      expect(find.text(uk.plansUnavailable), findsOneWidget);
    });

    testWidgets('a subscription started by a code switches the screen over', (
      tester,
    ) async {
      await open(tester);
      // Redeemed in the Play Store; the store reports it afterwards.
      await tester.runAsync(() async {
        gateway.push(activeAnnual);
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();

      expect(find.text(uk.proActive), findsOneWidget);
      expect(find.text(uk.havePromoCode), findsNothing);
    });

    testWidgets('is not offered with test payments or before the store is on', (
      tester,
    ) async {
      final testStore = SubscriptionController(
        gateway: gateway,
        clock: () => checkedAt,
        isTestStore: true,
      );
      addTearDown(testStore.dispose);
      await open(tester, controller: testStore);
      expect(find.text(uk.restorePurchase), findsOneWidget);
      expect(find.text(uk.havePromoCode), findsNothing);
    });

    testWidgets('is not offered while payments are switched off', (
      tester,
    ) async {
      final off = SubscriptionController();
      addTearDown(off.dispose);
      await open(tester, controller: off);
      expect(find.text(uk.havePromoCode), findsNothing);
    });

    test('the Google Play link carries the code safely', () {
      expect(
        playRedeemUri(' MARV-7 ').toString(),
        'https://play.google.com/redeem?code=MARV-7',
      );
      expect(playRedeemUri('a b&c=d').queryParameters, {'code': 'a b&c=d'});
    });
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('$platform: paywall and subscription view fit 320x568 at 3x '
        'text in every language', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      for (final language in AppLanguage.values) {
        // Each language starts as a customer who has not bought anything.
        SharedPreferences.setMockInitialValues({});
        final strings = AppStrings(language);
        // Built outside the test's fake clock, like the app's own controller,
        // so its store calls run when the screen waits for them.
        late FakeGateway store;
        late SubscriptionController controller;
        await tester.runAsync(() async {
          store = FakeGateway();
          controller = SubscriptionController(
            gateway: store,
            clock: () => checkedAt,
          );
        });

        await open(
          tester,
          controller: controller,
          strings: strings,
          size: const Size(320, 568),
          textScaler: const TextScaler.linear(3),
        );
        expect(tester.takeException(), isNull, reason: '$language paywall');

        // Everything down to the documents can be reached by scrolling.
        final list = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text(strings.privacyPolicy),
          300,
          scrollable: list,
          maxScrolls: 200,
        );
        expect(tester.takeException(), isNull, reason: '$language paywall');
        final buy = find.text(strings.startFreeTrial);
        await tester.scrollUntilVisible(
          buy,
          -200,
          scrollable: list,
          maxScrolls: 200,
        );
        // Scrolling back up finds the button just above the visible area;
        // bring all of it below the app bar, as a thumb would.
        for (var i = 0; i < 20; i++) {
          final view = tester.getRect(list);
          final button = tester.getRect(buy);
          if (button.top >= view.top && button.bottom <= view.bottom) break;
          final shift = button.top < view.top
              ? view.top - button.top + 40
              : view.bottom - button.bottom - 40;
          await tester.drag(list, Offset(0, shift));
          await tester.pumpAndSettle();
        }
        await tester.tap(buy);
        await tester.pumpAndSettle();
        expect(controller.isPremium, isTrue, reason: '$language');
        expect(tester.takeException(), isNull, reason: '$language active');

        // At this font size the confirmation message covers much of the
        // screen; let it go before scrolling what is underneath.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.drag(list, const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$language active');

        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
        await store.close();
        AccountDataStore.resetForTesting();
      }
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
