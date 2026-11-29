import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/help/help_catalog.dart';
import '../../core/legal/legal_links.dart';
import '../../core/localization/app_strings.dart';
import '../../core/subscription/subscription_controller.dart';
import '../../core/subscription/subscription_models.dart';
import '../../shared/utils/safe_scroll_padding.dart';
import '../../shared/widgets/help_hint.dart';
import 'subscription_text.dart';

/// The Pro screen: the paywall for someone without Pro, and the place to
/// see and manage the subscription for someone with it.
///
/// It opens only when a Pro feature is tapped or from Profile, never at
/// launch or over onboarding.
class GoProScreen extends StatefulWidget {
  const GoProScreen({super.key, required this.strings, this.subscription});

  final AppStrings strings;

  /// Defaults to the app-wide controller; tests pass their own.
  final SubscriptionController? subscription;

  @override
  State<GoProScreen> createState() => _GoProScreenState();
}

class _GoProScreenState extends State<GoProScreen> with WidgetsBindingObserver {
  late final SubscriptionController _subscription =
      widget.subscription ?? appSubscription;

  /// Null while the store is being asked.
  List<SubscriptionPlan>? _plans;
  bool _plansFailed = false;
  String? _selectedPlanId;

  /// A purchase or restore is with the store; nothing else may start.
  bool _busy = false;

  /// The Google Play redeem page was opened and the user has not been back
  /// since. Google Play does not tell the app what happened there.
  bool _awaitingRedeem = false;

  /// The app left the screen after that page was opened. A return without
  /// it, from a closed "open with" list say, is not a return from the page.
  bool _leftForRedeem = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subscription.addListener(_onSubscriptionChanged);
    if (_subscription.storeEnabled && !_subscription.isPremium) _loadPlans();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription.removeListener(_onSubscriptionChanged);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_awaitingRedeem) return;
    if (state != AppLifecycleState.resumed) {
      // Losing focus alone is not leaving the app.
      if (state != AppLifecycleState.inactive) _leftForRedeem = true;
      return;
    }
    _awaitingRedeem = false;
    if (!_leftForRedeem) return;
    // Back from Google Play: look for what the code started, once, so the
    // user does not have to tap Restore purchase.
    if (!_busy && !_subscription.isPremium) _restore(quiet: true);
  }

  void _onSubscriptionChanged() {
    if (!mounted) return;
    setState(() {
      // What was on offer before Pro is out of date once Pro is on: the
      // store gives a free trial once, and the purchase may have used it.
      if (_subscription.isPremium) {
        _plans = null;
        _plansFailed = false;
      }
    });
    // Pro ended while this screen was open: offer the plans again.
    if (!_subscription.isPremium && _plans == null && !_plansFailed) {
      _loadPlans();
    }
  }

  Future<void> _loadPlans() async {
    setState(() {
      _plans = null;
      _plansFailed = false;
    });
    try {
      final plans = await _subscription.loadPlans();
      // With Pro on there is nothing to offer, and nothing to keep for later.
      if (!mounted || _subscription.isPremium) return;
      // Yearly first: it is the better price and the one preselected.
      int rank(SubscriptionPlan plan) =>
          plan.period == PlanPeriod.annual ? 0 : 1;
      plans.sort((a, b) => rank(a).compareTo(rank(b)));
      setState(() {
        _plans = plans;
        _selectedPlanId = plans.isEmpty ? null : plans.first.id;
      });
    } on PurchaseFailure catch (failure) {
      if (kDebugMode) debugPrint('[GoPro] plans failed: $failure');
      if (mounted) setState(() => _plansFailed = true);
    } catch (error, stackTrace) {
      // Whatever went wrong, a spinner that never ends is no answer.
      _logUnexpected('plans', error, stackTrace);
      if (mounted) setState(() => _plansFailed = true);
    }
  }

  SubscriptionPlan? get _selectedPlan {
    for (final plan in _plans ?? const <SubscriptionPlan>[]) {
      if (plan.id == _selectedPlanId) return plan;
    }
    return null;
  }

  Future<void> _buy(SubscriptionPlan plan) async {
    final s = widget.strings;
    setState(() => _busy = true);
    try {
      await _subscription.purchase(plan);
      if (!mounted) return;
      // The store took the purchase; Pro is normally on already. If its
      // confirmation is still on the way, say so rather than claim it.
      _say(_subscription.isPremium ? s.proActivated : s.purchasePending);
    } on PurchaseFailure catch (failure) {
      if (kDebugMode) debugPrint('[GoPro] purchase failed: $failure');
      if (!mounted) return;
      final message = switch (failure.kind) {
        // Closing the payment sheet is a decision, not an error.
        PurchaseFailureKind.cancelled => null,
        PurchaseFailureKind.pending => s.purchasePending,
        // Maybe paid: nothing here may invite a second purchase.
        PurchaseFailureKind.unconfirmed => s.purchaseUnconfirmed,
        PurchaseFailureKind.network => s.networkErrorCheckConnection,
        PurchaseFailureKind.notAllowed => s.purchaseNotAllowed,
        PurchaseFailureKind.alreadyOwned => s.purchaseAlreadyOwned,
        PurchaseFailureKind.store ||
        PurchaseFailureKind.unknown => s.purchaseFailed,
      };
      if (message != null) _say(message);
    } catch (error, stackTrace) {
      // Not the store's answer. Its own failures arrive as a PurchaseFailure,
      // and so does anything that goes wrong once the store has been asked,
      // as "unconfirmed". What is left broke in the app before that, with
      // nothing paid, so asking to try again is honest.
      _logUnexpected('purchase', error, stackTrace);
      if (mounted) _say(s.purchaseFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// [quiet] is for a restore the user did not ask for: it speaks up only
  /// when it finds a purchase.
  Future<void> _restore({bool quiet = false}) async {
    final s = widget.strings;
    setState(() => _busy = true);
    try {
      final found = await _subscription.restore();
      if (!mounted) return;
      if (found) {
        _say(s.purchaseRestored);
      } else if (!quiet) {
        _say(s.nothingToRestore);
      }
    } on PurchaseFailure catch (failure) {
      if (kDebugMode) debugPrint('[GoPro] restore failed: $failure');
      if (!mounted || quiet) return;
      if (failure.kind == PurchaseFailureKind.cancelled) return;
      _say(switch (failure.kind) {
        PurchaseFailureKind.network => s.networkErrorCheckConnection,
        // Nothing was just paid here, so not the wording of a purchase.
        PurchaseFailureKind.unconfirmed => s.restoreUnconfirmed,
        _ => s.plansUnavailable,
      });
    } catch (error, stackTrace) {
      _logUnexpected('restore', error, stackTrace);
      if (mounted && !quiet) _say(s.plansUnavailable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Promo codes belong to the stores, so each store redeems its own:
  /// the App Store in its sheet, Google Play on its redeem page.
  Future<void> _redeemCode() async {
    final s = widget.strings;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        await _subscription.presentOfferCodeSheet();
      } on PurchaseFailure catch (failure) {
        if (kDebugMode) debugPrint('[GoPro] offer code failed: $failure');
        if (!mounted || failure.kind == PurchaseFailureKind.cancelled) return;
        _say(
          failure.kind == PurchaseFailureKind.network
              ? s.networkErrorCheckConnection
              : s.plansUnavailable,
        );
      } catch (error, stackTrace) {
        _logUnexpected('offer code', error, stackTrace);
        if (mounted) _say(s.plansUnavailable);
      }
      return;
    }
    final code = await showDialog<String>(
      context: context,
      builder: (_) => _PromoCodeDialog(strings: s),
    );
    if (code == null || !mounted) return;
    // Set before the page opens, so that leaving for it is not missed.
    _leftForRedeem = false;
    _awaitingRedeem = true;
    final opened = await _openRedeemPage(playRedeemUri(code));
    // A page that never opened redeemed nothing: no look at the store then.
    if (!opened) _awaitingRedeem = false;
  }

  /// Returns whether Google Play's redeem page opened. If it did not, the
  /// address is shown so it can still be typed elsewhere.
  Future<bool> _openRedeemPage(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (kDebugMode) debugPrint('[GoPro] could not open $uri: $e');
    }
    if (!opened && mounted) _say('${widget.strings.couldNotOpenLink} $uri');
    return opened;
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// For an error that is not a [PurchaseFailure]: the screen still says
  /// that [what] failed, and a debug build prints what it was and where.
  void _logUnexpected(String what, Object error, StackTrace stackTrace) {
    if (!kDebugMode) return;
    debugPrintStack(
      label: '[GoPro] $what failed: unexpected ${error.runtimeType}: $error',
      stackTrace: stackTrace,
      maxFrames: 12,
    );
  }

  /// The store this device buys from, for the cancellation wording.
  String get _deviceStoreName =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'App Store' : 'Google Play';

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final subscribed = _subscription.storeEnabled && _subscription.isPremium;
    return Scaffold(
      appBar: AppBar(
        // "Go Pro" is an invitation; a subscriber is looking at their plan.
        // Without a store nothing is on sale, so there is nowhere to "go".
        title: Text(
          !_subscription.storeEnabled
              ? 'Pro'
              : subscribed
              ? s.subscription
              : s.goPro,
        ),
        actions: const [HelpHint(HelpTopic.premium)],
      ),
      body: ListView(
        padding: safeScrollPadding(context),
        children: [
          if (_subscription.isTestStore)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(s.testPaymentsNotice),
              ),
            ),
          ...(!_subscription.storeEnabled
              ? _freeForNow(context)
              : _subscription.isPremium
              ? _active(context)
              : _paywall(context)),
        ],
      ),
    );
  }

  // ─── Before the store is switched on ──────────────────────────────────────

  /// Nothing can be bought yet, so nothing is locked either: say so instead
  /// of inviting the user to a purchase that does not exist.
  List<Widget> _freeForNow(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    return [
      Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_open_outlined, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                s.proFreeNowTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.proFreeNowBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      _Benefits(strings: s),
    ];
  }

  // ─── Paywall ──────────────────────────────────────────────────────────────

  List<Widget> _paywall(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final plans = _plans;
    final selected = _selectedPlan;

    return [
      // Signed in after buying as a guest, and the store kept the purchase
      // apart from this account: the way back comes before any new offer.
      if (_subscription.purchaseLeftWithGuest) ...[
        Card(
          elevation: 0,
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.proBoughtBeforeSignIn,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : _restore,
                  child: Text(s.restorePurchase),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
      _Intro(strings: s),
      const SizedBox(height: 12),
      _Benefits(strings: s),
      const SizedBox(height: 16),
      if (_plansFailed || (plans != null && plans.isEmpty)) ...[
        Text(
          _plansFailed ? s.plansLoadFailed : s.plansUnavailable,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Center(
          child: OutlinedButton.icon(
            onPressed: _loadPlans,
            icon: const Icon(Icons.refresh),
            label: Text(s.retry),
          ),
        ),
      ] else if (plans == null)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        )
      else ...[
        for (final plan in plans)
          _PlanCard(
            strings: s,
            plan: plan,
            savingsPercent: _savingsFor(plan, plans),
            selected: plan.id == _selectedPlanId,
            onSelected: _busy
                ? null
                : () => setState(() => _selectedPlanId = plan.id),
          ),
        const SizedBox(height: 8),
        if (selected != null) ...[
          FilledButton(
            onPressed: _busy ? null : () => _buy(selected),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: _busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    selected.trial != null ? s.startFreeTrial : s.subscribeNow,
                  ),
          ),
          const SizedBox(height: 12),
          // Price, period, renewal and how to cancel, next to the button
          // that starts the charge: both stores require all of it here.
          Text(
            _subscription.isTestStore
                ? s.testPaymentsNotice
                : purchaseTerms(selected, _deviceStoreName, s),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ],
      const SizedBox(height: 8),
      _Links(
        strings: s,
        onRestore: _busy ? null : _restore,
        // Test payments have no store behind them to take a code.
        showPromoCode: !_subscription.isTestStore,
        onPromoCode: _busy ? null : _redeemCode,
      ),
    ];
  }

  int? _savingsFor(SubscriptionPlan plan, List<SubscriptionPlan> plans) {
    if (plan.period != PlanPeriod.annual) return null;
    for (final other in plans) {
      if (other.period == PlanPeriod.monthly) {
        return annualSavingsPercent(plan, other);
      }
    }
    return null;
  }

  // ─── With Pro ─────────────────────────────────────────────────────────────

  List<Widget> _active(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final state = _subscription.state;
    final plan = planName(state.period, s);
    final nextStep = subscriptionNextStep(state, s);
    final boughtIn = storeName(state.store);

    return [
      Card(
        elevation: 0,
        color: cs.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.workspace_premium_outlined,
                    color: cs.onPrimaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.proActive,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              for (final line in [?plan, ?nextStep]) ...[
                const SizedBox(height: 6),
                Text(
                  line,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      if (state.hasBillingIssue) ...[
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: cs.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, color: cs.onErrorContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.proBillingIssue,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      const SizedBox(height: 12),
      // Bought through a store: it is changed and cancelled there, not here.
      if (boughtIn != null && !_subscription.isTestStore) ...[
        FilledButton.tonalIcon(
          onPressed: () => openLegalLink(
            context,
            s,
            manageSubscriptionUri(_subscription.state),
          ),
          icon: const Icon(Icons.open_in_new),
          label: Text(s.manageSubscription),
        ),
        if (boughtIn != _deviceStoreName) ...[
          const SizedBox(height: 8),
          Text(
            s.boughtInStore(boughtIn),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
      ],
      _Benefits(strings: s),
      const SizedBox(height: 8),
      _Links(strings: s, showRestore: false),
    ];
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.unlockProTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.unlockProBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final benefits = [
      (Icons.picture_as_pdf_outlined, strings.proReportExport),
      (Icons.cloud_done_outlined, strings.proCloudBackup),
      (Icons.radar_outlined, strings.proAutoDetection),
      (Icons.local_gas_station_outlined, strings.proFuelSummaries),
      (Icons.checklist_outlined, strings.proMonthlyCloseChecklist),
      (Icons.car_repair_outlined, strings.proMaintenanceReminders),
    ];
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.whatProIncludes,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            for (final (icon, label) in benefits)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(icon, size: 22, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(label, style: theme.textTheme.bodyLarge),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.strings,
    required this.plan,
    required this.savingsPercent,
    required this.selected,
    required this.onSelected,
  });

  final AppStrings strings;
  final SubscriptionPlan plan;
  final int? savingsPercent;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = cs.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        button: true,
        child: Material(
          color: selected ? cs.secondaryContainer : cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? cs.primary : cs.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onSelected,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: selected ? cs.primary : muted,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              plan.period == PlanPeriod.annual
                                  ? s.planAnnual
                                  : s.planMonthly,
                              style: theme.textTheme.titleMedium,
                            ),
                            if (savingsPercent case final percent?)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: cs.primary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  s.planSavings(percent),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: cs.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // The price with its period is the largest thing
                        // on the card.
                        Text(
                          planPrice(plan, s),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (plan.monthlyPriceText case final monthly?)
                          Text(
                            s.planMonthlyEquivalent(monthly),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: muted,
                            ),
                          ),
                        if (plan.trial case final trial?) ...[
                          const SizedBox(height: 4),
                          Text(
                            s.freeTrialLabel(trialLength(trial, s)),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Restore, Terms and Privacy. Both stores require them on the paywall.
class _Links extends StatelessWidget {
  const _Links({
    required this.strings,
    this.onRestore,
    this.showRestore = true,
    this.onPromoCode,
    this.showPromoCode = false,
  });

  final AppStrings strings;

  /// Null while a purchase is with the store.
  final VoidCallback? onRestore;

  /// False once Pro is on and there is nothing left to restore.
  final bool showRestore;

  /// Null while a purchase is with the store.
  final VoidCallback? onPromoCode;
  final bool showPromoCode;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final language = s.currentLanguage;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        if (showPromoCode)
          TextButton(onPressed: onPromoCode, child: Text(s.havePromoCode)),
        if (showRestore)
          TextButton(onPressed: onRestore, child: Text(s.restorePurchase)),
        TextButton(
          onPressed: () =>
              openLegalLink(context, s, LegalLinks.termsOfService(language)),
          child: Text(s.termsOfService),
        ),
        TextButton(
          onPressed: () =>
              openLegalLink(context, s, LegalLinks.privacyPolicy(language)),
          child: Text(s.privacyPolicy),
        ),
      ],
    );
  }
}

/// Takes a Google Play promo code and hands it to the Play Store, which is
/// where such a code is redeemed. Pops with the code, or null if closed.
class _PromoCodeDialog extends StatefulWidget {
  const _PromoCodeDialog({required this.strings});

  final AppStrings strings;

  @override
  State<_PromoCodeDialog> createState() => _PromoCodeDialogState();
}

class _PromoCodeDialogState extends State<_PromoCodeDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    final note = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final code = _code.text.trim();
    return AlertDialog(
      title: Text(s.promoCodeTitle),
      // The title scrolls with the text: with a large font the title and the
      // buttons alone are taller than a small phone.
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // What a code really gives: a free period, then a paid plan.
          Text(s.promoCodeBody),
          const SizedBox(height: 16),
          TextField(
            controller: _code,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: s.promoCodeFieldLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          // Directly under the field: its "there" is Google Play.
          Text(s.promoCodeAlternative, style: note),
          const SizedBox(height: 8),
          // Google Play neither sends the user back nor reports to the app.
          Text(s.promoCodeAfterRedeem, style: note),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.close),
        ),
        FilledButton(
          onPressed: code.isEmpty
              ? null
              : () => Navigator.of(context).pop(code),
          child: Text(s.redeemInGooglePlay),
        ),
      ],
    );
  }
}
