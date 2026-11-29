import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:route_mint_app/core/subscription/revenuecat_gateway.dart';
import 'package:route_mint_app/core/subscription/subscription_models.dart';

const _asked = '2026-11-12T10:00:00Z';

EntitlementInfo entitlement({
  bool isActive = true,
  bool willRenew = true,
  String product = 'marvroute_pro_annual',
  String? basePlan,
  Store store = Store.playStore,
  PeriodType periodType = PeriodType.normal,
  String? expires = '2027-11-12T10:00:00Z',
  String? billingIssue,
}) => EntitlementInfo(
  'pro',
  isActive,
  willRenew,
  '2026-11-12T09:00:00Z',
  '2026-11-12T09:00:00Z',
  product,
  true,
  store: store,
  periodType: periodType,
  expirationDate: expires,
  billingIssueDetectedAt: billingIssue,
  productPlanIdentifier: basePlan,
);

CustomerInfo customer({
  EntitlementInfo? pro,
  String requestDate = _asked,
  String? managementURL,
  String entitlementId = 'pro',
}) => CustomerInfo(
  EntitlementInfos(
    {entitlementId: ?pro},
    {if (pro != null && pro.isActive) entitlementId: pro},
  ),
  const {},
  const [],
  const [],
  const [],
  '2026-01-01T00:00:00Z',
  'user',
  const {},
  requestDate,
  managementURL: managementURL,
);

SubscriptionState stateOf(CustomerInfo info) =>
    stateFromCustomerInfo(info, entitlementId: 'pro');

const _context = PresentedOfferingContext('default', null, null);

Package package({
  PackageType type = PackageType.annual,
  String id = r'$rc_annual',
  String product = 'marvroute_pro_annual',
  double price = 39.99,
  String priceText = r'$39.99',
  String? period = 'P1Y',
  String? perMonth = r'$3.33',
  IntroductoryPrice? intro,
  SubscriptionOption? option,
}) => Package(
  id,
  type,
  StoreProduct(
    product,
    'All Pro features',
    'MarV Route Pro',
    price,
    priceText,
    'USD',
    introductoryPrice: intro,
    defaultOption: option,
    subscriptionPeriod: period,
    pricePerMonthString: perMonth,
  ),
  _context,
);

/// A Google Play base plan, optionally with a free first phase.
SubscriptionOption playOption({Period? free}) {
  const year = Period(PeriodUnit.year, 1, 'P1Y');
  const full = PricingPhase(
    year,
    RecurrenceMode.infiniteRecurring,
    null,
    Price(r'$39.99', 39990000, 'USD'),
    null,
  );
  final freePhase = free == null
      ? null
      : PricingPhase(
          free,
          RecurrenceMode.finiteRecurring,
          1,
          const Price('Free', 0, 'USD'),
          OfferPaymentMode.freeTrial,
        );
  return SubscriptionOption(
    'annual',
    'marvroute_pro:annual',
    'marvroute_pro',
    [?freePhase, full],
    const [],
    free == null,
    year,
    false,
    full,
    freePhase,
    null,
    _context,
    null,
  );
}

void main() {
  group('customer record', () {
    test('an active yearly subscription', () {
      final state = stateOf(
        customer(
          pro: entitlement(),
          managementURL: 'https://play.google.com/store/account/subscriptions',
        ),
      );

      expect(state.entitled, isTrue);
      expect(state.period, PlanPeriod.annual);
      expect(state.expiresAt, DateTime.utc(2027, 11, 12, 10).toLocal());
      expect(state.willRenew, isTrue);
      expect(state.inTrial, isFalse);
      expect(state.hasBillingIssue, isFalse);
      expect(state.store, SubscriptionStore.playStore);
      expect(state.managementUrl?.host, 'play.google.com');
      expect(state.checkedAt, DateTime.utc(2026, 11, 12, 10).toLocal());
      expect(state.isPremiumAt(DateTime.utc(2026, 12)), isTrue);
    });

    test('someone who never bought anything', () {
      final state = stateOf(customer());
      expect(state.entitled, isFalse);
      expect(state.isPremiumAt(DateTime.utc(2026, 12)), isFalse);
      // Still records that the store was asked.
      expect(state.checkedAt, isNotNull);
    });

    test('another entitlement does not unlock Pro', () {
      final state = stateOf(
        customer(pro: entitlement(), entitlementId: 'something_else'),
      );
      expect(state.entitled, isFalse);
    });

    test('a cancelled subscription keeps its paid time', () {
      final state = stateOf(customer(pro: entitlement(willRenew: false)));
      expect(state.entitled, isTrue);
      expect(state.willRenew, isFalse);
      expect(state.isPremiumAt(DateTime.utc(2027, 11, 12, 9)), isTrue);
      expect(state.isPremiumAt(DateTime.utc(2027, 11, 12, 11)), isFalse);
    });

    test('an expired or refunded subscription is off', () {
      final state = stateOf(
        customer(
          pro: entitlement(
            isActive: false,
            willRenew: false,
            expires: '2026-11-01T10:00:00Z',
          ),
        ),
      );
      expect(state.entitled, isFalse);
      expect(state.isPremiumAt(DateTime.utc(2026, 11, 12, 11)), isFalse);
    });

    test('a trial, a billing problem and the App Store are recognised', () {
      final state = stateOf(
        customer(
          pro: entitlement(
            periodType: PeriodType.trial,
            store: Store.appStore,
            billingIssue: '2026-11-11T10:00:00Z',
            product: 'marvroute_pro_monthly',
          ),
        ),
      );
      expect(state.inTrial, isTrue);
      expect(state.hasBillingIssue, isTrue);
      expect(state.store, SubscriptionStore.appStore);
      expect(state.period, PlanPeriod.monthly);
    });

    test('a Google Play base plan names the period', () {
      final state = stateOf(
        customer(
          pro: entitlement(product: 'marvroute_pro', basePlan: 'monthly'),
        ),
      );
      expect(state.period, PlanPeriod.monthly);
    });

    test('a grant with no end date and no store', () {
      final state = stateOf(
        customer(
          pro: entitlement(
            expires: null,
            store: Store.promotional,
            product: 'rc_promo_pro_lifetime',
          ),
        ),
      );
      expect(state.entitled, isTrue);
      expect(state.expiresAt, isNull);
      expect(state.store, SubscriptionStore.other);
      expect(state.isPremiumAt(DateTime.utc(2040)), isTrue);
    });

    test('an old cached answer still counts as of when it was given', () {
      // Offline for days: the SDK re-judges its cached record against the
      // device clock and flags it inactive, but it was active when the
      // store answered, and the renewal grace is decided by the app.
      final state = stateOf(
        customer(
          pro: entitlement(isActive: false, expires: '2026-11-13T10:00:00Z'),
        ),
      );
      expect(state.entitled, isTrue);
      expect(state.isPremiumAt(DateTime.utc(2026, 11, 14, 10)), isTrue);
      expect(state.isPremiumAt(DateTime.utc(2026, 11, 17, 10)), isFalse);
    });
  });

  group('plans', () {
    test('a yearly plan with its store price and per-month figure', () {
      final plan = planFromPackage(package(), appStoreTrialEligible: false)!;
      expect(plan.id, r'$rc_annual');
      expect(plan.period, PlanPeriod.annual);
      expect(plan.priceText, r'$39.99');
      expect(plan.price, 39.99);
      expect(plan.currencyCode, 'USD');
      expect(plan.monthlyPriceText, r'$3.33');
      expect(plan.trial, isNull);
    });

    test('a monthly plan has no per-month line of its own', () {
      final plan = planFromPackage(
        package(
          type: PackageType.monthly,
          id: r'$rc_monthly',
          price: 4.99,
          priceText: r'$4.99',
          period: 'P1M',
          perMonth: r'$4.99',
        ),
        appStoreTrialEligible: false,
      )!;
      expect(plan.period, PlanPeriod.monthly);
      expect(plan.monthlyPriceText, isNull);
    });

    test('a custom package is placed by its billing period', () {
      final plan = planFromPackage(
        package(type: PackageType.custom, id: 'yearly_promo'),
        appStoreTrialEligible: false,
      )!;
      expect(plan.period, PlanPeriod.annual);
    });

    test('anything that is not monthly or yearly is left off the paywall', () {
      for (final type in [PackageType.lifetime, PackageType.weekly]) {
        expect(
          planFromPackage(
            package(
              type: type,
              period: type == PackageType.weekly ? 'P1W' : null,
            ),
            appStoreTrialEligible: true,
          ),
          isNull,
          reason: '$type',
        );
      }
    });

    test('Google Play: a free first phase is the trial', () {
      final plan = planFromPackage(
        package(
          option: playOption(free: const Period(PeriodUnit.day, 7, 'P7D')),
        ),
        appStoreTrialEligible: false,
      )!;
      expect(plan.trial, const FreeTrial(7, TrialUnit.day));
    });

    test('Google Play: no free phase, no trial', () {
      final plan = planFromPackage(
        package(option: playOption()),
        appStoreTrialEligible: true,
      )!;
      expect(plan.trial, isNull);
    });

    test('App Store: the trial shows only to someone who can still get it', () {
      const intro = IntroductoryPrice(0, 'Free', 'P1W', 1, PeriodUnit.week, 1);
      expect(
        planFromPackage(
          package(intro: intro),
          appStoreTrialEligible: true,
        )!.trial,
        const FreeTrial(1, TrialUnit.week),
      );
      expect(
        planFromPackage(
          package(intro: intro),
          appStoreTrialEligible: false,
        )!.trial,
        isNull,
      );
    });

    test('App Store: a discounted first period is not called free', () {
      const intro = IntroductoryPrice(
        0.99,
        r'$0.99',
        'P1M',
        1,
        PeriodUnit.month,
        1,
      );
      expect(
        planFromPackage(
          package(intro: intro),
          appStoreTrialEligible: true,
        )!.trial,
        isNull,
      );
    });
  });

  group('store errors', () {
    PurchaseFailureKind kindOf(
      PurchasesErrorCode code, {
      bool confirmsPurchase = false,
    }) => failureFromPlatformException(
      PlatformException(code: '${code.index}', message: 'details'),
      confirmsPurchase: confirmsPurchase,
    ).kind;

    /// What RevenueCat reports when it could not check a purchase the store
    /// had already handed over.
    const afterTheStore = [
      PurchasesErrorCode.invalidReceiptError,
      PurchasesErrorCode.missingReceiptFileError,
      PurchasesErrorCode.invalidCredentialsError,
      PurchasesErrorCode.unexpectedBackendResponseError,
      PurchasesErrorCode.unknownBackendError,
    ];

    test('a purchase or restore that could not be checked may have been '
        'paid for', () {
      for (final code in afterTheStore) {
        expect(
          kindOf(code, confirmsPurchase: true),
          PurchaseFailureKind.unconfirmed,
          reason: code.name,
        );
      }
    });

    test('the same errors outside a purchase promise no payment', () {
      // Loading the plans or reading the state takes no money.
      for (final code in afterTheStore) {
        expect(kindOf(code), PurchaseFailureKind.unknown, reason: code.name);
      }
    });

    test('every other error of a purchase keeps its meaning', () {
      for (final code in PurchasesErrorCode.values) {
        if (afterTheStore.contains(code)) continue;
        expect(
          kindOf(code, confirmsPurchase: true),
          kindOf(code),
          reason: code.name,
        );
      }
      for (final (code, kind) in [
        (
          PurchasesErrorCode.purchaseCancelledError,
          PurchaseFailureKind.cancelled,
        ),
        (PurchasesErrorCode.paymentPendingError, PurchaseFailureKind.pending),
        (PurchasesErrorCode.networkError, PurchaseFailureKind.network),
        (
          PurchasesErrorCode.offlineConnectionError,
          PurchaseFailureKind.network,
        ),
        (
          PurchasesErrorCode.purchaseNotAllowedError,
          PurchaseFailureKind.notAllowed,
        ),
        (
          PurchasesErrorCode.productAlreadyPurchasedError,
          PurchaseFailureKind.alreadyOwned,
        ),
        (PurchasesErrorCode.storeProblemError, PurchaseFailureKind.store),
      ]) {
        expect(kindOf(code, confirmsPurchase: true), kind, reason: code.name);
      }
    });

    test('closing the payment sheet is a cancellation', () {
      expect(
        kindOf(PurchasesErrorCode.purchaseCancelledError),
        PurchaseFailureKind.cancelled,
      );
    });

    test('ask-to-buy and slow payments are pending, not failed', () {
      expect(
        kindOf(PurchasesErrorCode.paymentPendingError),
        PurchaseFailureKind.pending,
      );
    });

    test('connection problems are told apart from store problems', () {
      for (final code in [
        PurchasesErrorCode.networkError,
        PurchasesErrorCode.offlineConnectionError,
        PurchasesErrorCode.productRequestTimeout,
      ]) {
        expect(kindOf(code), PurchaseFailureKind.network, reason: code.name);
      }
      expect(
        kindOf(PurchasesErrorCode.storeProblemError),
        PurchaseFailureKind.store,
      );
      expect(
        kindOf(PurchasesErrorCode.purchaseNotAllowedError),
        PurchaseFailureKind.notAllowed,
      );
      expect(
        kindOf(PurchasesErrorCode.productAlreadyPurchasedError),
        PurchaseFailureKind.alreadyOwned,
      );
    });

    test('codes the SDK does not explain never crash the app', () {
      for (final code in ['not-a-number', '9999', '']) {
        expect(
          failureFromPlatformException(PlatformException(code: code)).kind,
          PurchaseFailureKind.unknown,
          reason: code,
        );
      }
    });
  });

  group('what a store error writes to the debug log', () {
    PurchaseFailure failureOf(
      PurchasesErrorCode code, {
      String? message = 'details',
      Object? details,
    }) => failureFromPlatformException(
      PlatformException(
        code: '${code.index}',
        message: message,
        details: details,
      ),
    );

    test("iPhone: the store's own reason follows the SDK's code", () {
      // As the plugin hands it over when the Apple Account sign-in fails
      // and StoreKit reports an error rather than a cancellation.
      final failure = failureOf(
        PurchasesErrorCode.storeProblemError,
        message: 'There was a problem with the App Store.',
        details: <Object?, Object?>{
          'code': 2,
          'message': 'There was a problem with the App Store.',
          'readableErrorCode': 'STORE_PROBLEM',
          'readable_error_code': 'STORE_PROBLEM',
          'underlyingErrorMessage':
              'The operation couldn’t be completed. (AMSErrorDomain error 100.)',
          'storeError': <Object?, Object?>{
            'code': 100,
            'domain': 'AMSErrorDomain',
            'message': 'Authentication Failed',
          },
          'userCancelled': false,
        },
      );

      expect(failure.kind, PurchaseFailureKind.store);
      expect(
        failure.detail,
        'storeProblemError: There was a problem with the App Store. '
        '| STORE_PROBLEM '
        '| underlying: The operation couldn’t be completed. '
        '(AMSErrorDomain error 100.) '
        '| store: AMSErrorDomain 100 Authentication Failed',
      );
      // The Pro screen prints the failure itself.
      expect(
        '$failure',
        contains('store: AMSErrorDomain 100 Authentication Failed'),
      );
    });

    test('an underlying message that repeats the store error is said once', () {
      final failure = failureOf(
        PurchasesErrorCode.storeProblemError,
        details: <Object?, Object?>{
          'underlyingErrorMessage': 'Cannot connect to iTunes Store',
          'storeError': <Object?, Object?>{
            'code': 0,
            'domain': 'SKErrorDomain',
            'message': 'Cannot connect to iTunes Store',
          },
        },
      );
      expect(
        failure.detail,
        'storeProblemError: details '
        '| store: SKErrorDomain 0 Cannot connect to iTunes Store',
      );
    });

    test('Android, which passes no store error, gives the underlying '
        'message', () {
      final failure = failureOf(
        PurchasesErrorCode.storeProblemError,
        details: <Object?, Object?>{
          'readableErrorCode': 'StoreProblemError',
          'underlyingErrorMessage':
              'Error when purchasing. Response code: SERVICE_UNAVAILABLE',
          'userCancelled': false,
        },
      );
      expect(
        failure.detail,
        'storeProblemError: details | StoreProblemError '
        '| underlying: Error when purchasing. '
        'Response code: SERVICE_UNAVAILABLE',
      );
    });

    test('a cancelled purchase has no reason to add, only its code', () {
      // StoreKit reports a failed Apple Account sign-in as a cancellation,
      // and the SDK then passes on no underlying error at all.
      final failure = failureOf(
        PurchasesErrorCode.purchaseCancelledError,
        message: 'Purchase was cancelled.',
        details: <Object?, Object?>{
          'code': 1,
          'message': 'Purchase was cancelled.',
          'readableErrorCode': 'PURCHASE_CANCELLED',
          'readable_error_code': 'PURCHASE_CANCELLED',
          'underlyingErrorMessage': '',
          'userCancelled': true,
        },
      );
      expect(failure.kind, PurchaseFailureKind.cancelled);
      expect(
        failure.detail,
        'purchaseCancelledError: Purchase was cancelled. | PURCHASE_CANCELLED',
      );
    });

    test('without details it reads as it always did', () {
      for (final details in <Object?>[
        null,
        'text',
        42,
        ['a', 'list'],
        <Object?, Object?>{},
      ]) {
        expect(
          failureOf(PurchasesErrorCode.networkError, details: details).detail,
          'networkError: details',
          reason: '$details',
        );
      }
      expect(
        failureFromPlatformException(PlatformException(code: 'x')).detail,
        'unknownError: null',
      );
    });

    test('only the named fields are read: a receipt, a customer record or '
        'an account never reach the log', () {
      const account = 'k3Jf9sQ2xLpA7mNc1VbT5yHd8wZe';
      final failure = failureOf(
        PurchasesErrorCode.invalidReceiptError,
        message: 'The receipt is not valid.',
        details: <Object?, Object?>{
          'readableErrorCode': 'INVALID_RECEIPT',
          'underlyingErrorMessage': <Object?, Object?>{'appUserID': account},
          'receipt': 'MIIUVQYJKoZIhvcNAQcCoIIURjCCFEICAQExCzAJ',
          'appUserID': account,
          'customerInfo': <Object?, Object?>{'originalAppUserId': account},
          'storeError': <Object?, Object?>{
            'code': 3,
            'domain': 'SKErrorDomain',
            'message': 'Unknown error',
            'userInfo': <Object?, Object?>{'account': 'driver@example.com'},
          },
        },
      );
      expect(
        failure.detail,
        'invalidReceiptError: The receipt is not valid. | INVALID_RECEIPT '
        '| store: SKErrorDomain 3 Unknown error',
      );
      for (final secret in [account, 'MIIUV', 'example.com']) {
        expect(failure.detail, isNot(contains(secret)), reason: secret);
      }
    });

    test('an address, an account or a token inside a message is struck '
        'out, and ordinary words are kept', () {
      final failure = failureOf(
        PurchasesErrorCode.storeProblemError,
        message: 'Sign in failed for driver@example.com',
        details: <Object?, Object?>{
          'readableErrorCode': 'PRODUCT_NOT_AVAILABLE_FOR_PURCHASE',
          'underlyingErrorMessage':
              'No subscriber k3Jf9sQ2xLpA7mNc1VbT5yHd8wZe for transaction '
              '2000000123456789',
          'storeError': <Object?, Object?>{
            'code': -5000,
            'domain': 'AMSServerErrorDomain',
            'message':
                'Rejected eyJhbGciOiJFUzI1NiIsIng1YyI6WyJNSUlF'
                '.eyJ0cmFuc2FjdGlvbklkIjoiMjAwMDAw at +15551234567',
          },
        },
      );
      expect(
        failure.detail,
        'storeProblemError: Sign in failed for <e-mail> '
        '| PRODUCT_NOT_AVAILABLE_FOR_PURCHASE '
        '| underlying: No subscriber <hidden> for transaction <hidden> '
        '| store: AMSServerErrorDomain -5000 '
        'Rejected <hidden>.<hidden> at <hidden>',
      );
    });

    test('a long message over several lines becomes one short line', () {
      final detail = failureOf(
        PurchasesErrorCode.storeProblemError,
        message: 'first line\n  second line\t${'word ' * 200}',
      ).detail!;
      expect(detail, startsWith('storeProblemError: first line second line '));
      expect(detail, isNot(contains('\n')));
      expect(detail, endsWith('…'));
      expect(detail.length, lessThan(300));
    });

    test('details of an unexpected shape never crash the app', () {
      for (final details in <Object?>[
        <Object?, Object?>{'storeError': 'text'},
        <Object?, Object?>{'storeError': <Object?, Object?>{}},
        <Object?, Object?>{
          'storeError': <Object?, Object?>{'message': 7, 'code': 'x'},
        },
        <Object?, Object?>{'readableErrorCode': 7, 1: 2},
        <Object?, Object?>{
          'underlyingErrorMessage': ['a', 'list'],
        },
      ]) {
        expect(
          failureOf(PurchasesErrorCode.storeProblemError, details: details),
          isA<PurchaseFailure>().having(
            (failure) => failure.detail,
            'detail',
            startsWith('storeProblemError: details'),
          ),
          reason: '$details',
        );
      }
    });
  });

  group('an error that does not come from the store SDK', () {
    test('may have followed a payment after a purchase or a restore, and '
        'only then', () {
      final error = StateError('answer could not be read');
      expect(
        failureFromUnexpectedError(error, confirmsPurchase: true).kind,
        PurchaseFailureKind.unconfirmed,
      );
      expect(
        failureFromUnexpectedError(error).kind,
        PurchaseFailureKind.unknown,
      );
    });

    test('is named in the debug log, without what it may quote', () {
      expect(
        failureFromUnexpectedError(
          StateError('answer could not be read'),
        ).detail,
        'unexpected StateError: Bad state: answer could not be read',
      );
      final quoting = failureFromUnexpectedError(
        const FormatException('Unexpected character', 'driver@example.com'),
      ).detail!;
      expect(quoting, startsWith('unexpected FormatException: '));
      expect(quoting, isNot(contains('example.com')));
    });
  });
}
