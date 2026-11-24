import 'subscription_models.dart';

/// The app's only door to a store. Everything behind it — RevenueCat, the
/// App Store, Google Play, product identifiers — stays out of the rest of
/// the code, which only ever asks whether Pro is on.
///
/// Calls fail with [PurchaseFailure].
abstract interface class PurchaseGateway {
  /// Connects to the store for [appUserId], or for an anonymous customer
  /// when it is null. Called once, before anything else.
  Future<void> start(String? appUserId);

  /// Follows the app's account: a signed-in account keeps its subscription
  /// across devices and platforms, null goes back to an anonymous customer.
  Future<void> switchUser(String? appUserId);

  /// What the store knows now. The store SDK answers from what it last
  /// heard while that is recent, and whenever it is offline, with the
  /// original time in [SubscriptionState.checkedAt].
  Future<SubscriptionState> currentState();

  /// What the store's server knows now, after it has been sent any purchase
  /// it has not confirmed yet. Never answered from what the store SDK last
  /// heard, which a payment that could not be confirmed is missing from.
  Future<SubscriptionState> confirmedState();

  /// Changes the app did not ask for: a renewal, a refund, a pending
  /// purchase being approved.
  Stream<SubscriptionState> get updates;

  /// The plans on sale to this customer, with their own prices and trial.
  Future<List<SubscriptionPlan>> plans();

  /// Fails with [PurchaseFailureKind.unconfirmed] when the store may have
  /// taken the payment but it could not be confirmed.
  Future<SubscriptionState> purchase(SubscriptionPlan plan);

  /// Finds purchases made earlier with the same store account, for a new
  /// phone or a reinstall. Fails with [PurchaseFailureKind.unconfirmed] when
  /// a purchase may be there but could not be confirmed.
  Future<SubscriptionState> restore();

  /// Opens the App Store's own sheet for typing an offer code. iOS only:
  /// Google Play takes its promo codes in the Play Store or on its payment
  /// screen. A subscription started this way arrives through [updates].
  Future<void> presentOfferCodeSheet();
}
