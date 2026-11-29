import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:route_mint_app/core/subscription/revenuecat_gateway.dart';
import 'package:route_mint_app/core/subscription/subscription_models.dart';

/// One yearly package, as the native SDK hands an offering to Dart.
const _offerings = <String, Object?>{
  'all': <String, Object?>{'default': _offering},
  'current': _offering,
};

const _offering = <String, Object?>{
  'identifier': 'default',
  'serverDescription': 'Pro',
  'metadata': <String, Object?>{},
  'availablePackages': [
    <String, Object?>{
      'identifier': r'$rc_annual',
      'packageType': 'ANNUAL',
      'product': <String, Object?>{
        'identifier': 'marvroute_pro_annual',
        'description': 'All Pro features',
        'title': 'MarV Route Pro',
        'price': 39.99,
        'priceString': r'$39.99',
        'currencyCode': 'USD',
        'subscriptionPeriod': 'P1Y',
      },
      'presentedOfferingContext': <String, Object?>{
        'offeringIdentifier': 'default',
      },
    },
  ],
};

/// A customer without purchases, as the native SDK hands it to Dart.
const _customer = <String, Object?>{
  'originalAppUserId': 'user',
  'entitlements': <String, Object?>{
    'all': <String, Object?>{},
    'active': <String, Object?>{},
    'verification': 'NOT_REQUESTED',
  },
  'activeSubscriptions': <Object?>[],
  'allExpirationDates': <String, Object?>{},
  'allPurchasedProductIdentifiers': <Object?>[],
  'firstSeen': '2026-01-01T00:00:00Z',
  'requestDate': '2026-11-12T10:00:00Z',
  'allPurchaseDates': <String, Object?>{},
  'nonSubscriptionTransactions': <Object?>[],
};

/// The gateway against a native SDK whose calls fail on request, to see
/// which of them read a failed check as a payment that may have been taken.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('purchases_flutter');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late RevenueCatGateway gateway;

  /// The error each native method answers with, by method name.
  late Map<String, PurchasesErrorCode> failures;

  /// Every native method called, in order.
  late List<String> asked;

  /// What a native method answers instead of its usual answer, by method
  /// name: for answers the plugin cannot read.
  late Map<String, Object?> answers;

  setUp(() {
    failures = {};
    asked = [];
    answers = {};
    gateway = RevenueCatGateway(apiKey: 'test', entitlementId: 'pro');
    messenger.setMockMethodCallHandler(channel, (call) async {
      asked.add(call.method);
      final failure = failures[call.method];
      if (failure != null) {
        throw PlatformException(code: '${failure.index}', message: 'details');
      }
      if (answers.containsKey(call.method)) return answers[call.method];
      return switch (call.method) {
        'getOfferings' => _offerings,
        'getCustomerInfo' => _customer,
        _ => null,
      };
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Matcher failsAs(PurchaseFailureKind kind) =>
      throwsA(isA<PurchaseFailure>().having((f) => f.kind, 'kind', kind));

  test('a purchase that could not be checked is unconfirmed, not '
      'failed', () async {
    final plan = (await gateway.plans()).single;
    for (final code in [
      PurchasesErrorCode.invalidReceiptError,
      PurchasesErrorCode.invalidCredentialsError,
      PurchasesErrorCode.unknownBackendError,
    ]) {
      failures['purchasePackage'] = code;
      await expectLater(
        gateway.purchase(plan),
        failsAs(PurchaseFailureKind.unconfirmed),
        reason: code.name,
      );
    }
  });

  test('a restore that could not be checked is unconfirmed too', () async {
    failures['restorePurchases'] = PurchasesErrorCode.invalidCredentialsError;
    await expectLater(
      gateway.restore(),
      failsAs(PurchaseFailureKind.unconfirmed),
    );
  });

  test('the same error takes no payment while loading plans or reading '
      'the state', () async {
    failures
      ..['getOfferings'] = PurchasesErrorCode.invalidCredentialsError
      ..['getCustomerInfo'] = PurchasesErrorCode.unknownBackendError;
    await expectLater(gateway.plans(), failsAs(PurchaseFailureKind.unknown));
    await expectLater(
      gateway.currentState(),
      failsAs(PurchaseFailureKind.unknown),
    );
    await expectLater(
      gateway.confirmedState(),
      failsAs(PurchaseFailureKind.unknown),
    );
  });

  test('confirming drops what the SDK remembers before it reads, so the '
      'answer comes from RevenueCat', () async {
    final state = await gateway.confirmedState();
    expect(asked, ['invalidateCustomerInfoCache', 'getCustomerInfo']);
    expect(state.entitled, isFalse);
    expect(state.checkedAt, DateTime.utc(2026, 11, 12, 10).toLocal());

    // An ordinary read leaves the SDK's memory alone.
    asked.clear();
    await gateway.currentState();
    expect(asked, ['getCustomerInfo']);
  });

  test('confirming without a connection fails like any read', () async {
    failures['getCustomerInfo'] = PurchasesErrorCode.networkError;
    await expectLater(
      gateway.confirmedState(),
      failsAs(PurchaseFailureKind.network),
    );
  });

  test('a purchase keeps its other failures', () async {
    final plan = (await gateway.plans()).single;
    for (final (code, kind) in [
      (
        PurchasesErrorCode.purchaseCancelledError,
        PurchaseFailureKind.cancelled,
      ),
      (PurchasesErrorCode.paymentPendingError, PurchaseFailureKind.pending),
      (PurchasesErrorCode.networkError, PurchaseFailureKind.network),
      (
        PurchasesErrorCode.productAlreadyPurchasedError,
        PurchaseFailureKind.alreadyOwned,
      ),
      (PurchasesErrorCode.storeProblemError, PurchaseFailureKind.store),
    ]) {
      failures['purchasePackage'] = code;
      await expectLater(
        gateway.purchase(plan),
        failsAs(kind),
        reason: code.name,
      );
    }
  });

  group('an answer the plugin cannot read', () {
    test('after a purchase the payment may have been taken: unconfirmed, '
        'and never an error of another kind', () async {
      final plan = (await gateway.plans()).single;
      final unreadable = <Object?>[
        // Nothing at all.
        null,
        // The customer record without the transaction.
        const <String, Object?>{'customerInfo': _customer},
        'not a purchase',
      ];
      for (final answer in unreadable) {
        answers['purchasePackage'] = answer;
        await expectLater(
          gateway.purchase(plan),
          throwsA(
            isA<PurchaseFailure>()
                .having((f) => f.kind, 'kind', PurchaseFailureKind.unconfirmed)
                .having((f) => f.detail, 'detail', startsWith('unexpected ')),
          ),
          reason: '$answer',
        );
      }
      // The store was asked every time, so each may have been paid for.
      expect(
        asked.where((method) => method == 'purchasePackage'),
        hasLength(unreadable.length),
      );
    });

    test('after a restore it is unconfirmed too', () async {
      answers['restorePurchases'] = 'not a customer';
      await expectLater(
        gateway.restore(),
        failsAs(PurchaseFailureKind.unconfirmed),
      );
    });

    test('takes no payment while connecting, loading plans or reading the '
        'state', () async {
      answers
        ..['isConfigured'] = 'not a yes or no'
        ..['getOfferings'] = 'not an offering'
        ..['getCustomerInfo'] = 'not a customer';
      await expectLater(
        gateway.start('user'),
        failsAs(PurchaseFailureKind.unknown),
      );
      await expectLater(gateway.plans(), failsAs(PurchaseFailureKind.unknown));
      await expectLater(
        gateway.currentState(),
        failsAs(PurchaseFailureKind.unknown),
      );
      await expectLater(
        gateway.confirmedState(),
        failsAs(PurchaseFailureKind.unknown),
      );
    });
  });

  test('a plan that is no longer on offer fails before the store is asked, '
      'so nothing was paid', () async {
    await expectLater(
      gateway.purchase(
        const SubscriptionPlan(
          id: r'$rc_annual',
          period: PlanPeriod.annual,
          priceText: r'$39.99',
          price: 39.99,
          currencyCode: 'USD',
        ),
      ),
      failsAs(PurchaseFailureKind.store),
    );
    expect(asked, isEmpty);
  });

  test('a build without the native SDK fails as a store problem, with no '
      'payment to confirm', () async {
    messenger.setMockMethodCallHandler(channel, null);
    await expectLater(gateway.restore(), failsAs(PurchaseFailureKind.store));
  });
}
