import 'package:flutter/material.dart';

import '../../core/legal/legal_links.dart';
import '../../core/localization/app_strings.dart';
import '../../core/subscription/subscription_controller.dart';
import '../subscription/subscription_text.dart';

/// Asks before the account and its data are deleted. Pops with true to go
/// ahead.
///
/// Deleting the account does not reach the store, so while a subscription
/// bought there is set to renew, the dialog says so and leads to the page
/// where it is cancelled.
class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({
    super.key,
    required this.strings,
    required this.subscription,
  });

  final AppStrings strings;
  final SubscriptionController subscription;

  /// The store that will charge this account again, or null when there is
  /// nothing to cancel there: no store in this build, test payments, no
  /// Pro, Pro that did not come from a store, or one already cancelled.
  String? get _billingStore {
    if (!subscription.storeEnabled || subscription.isTestStore) return null;
    final state = subscription.state;
    if (!subscription.isPremium || !state.willRenew) return null;
    return storeName(state.store);
  }

  @override
  Widget build(BuildContext context) {
    final s = strings;
    // Follows the store: cancelling there and coming back ends the warning.
    return ListenableBuilder(
      listenable: subscription,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final store = _billingStore;
        return AlertDialog(
          icon: Icon(Icons.delete_forever_outlined, color: scheme.error),
          title: Text(s.deleteAccountConfirmTitle),
          // With the warning the text is too long for a small phone.
          scrollable: store != null,
          content: store == null
              ? Text(s.deleteAccountConfirmBody)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(s.deleteAccountConfirmBody),
                    const SizedBox(height: 12),
                    Text(
                      s.deleteAccountKeepsSubscription(store),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => openLegalLink(
                        context,
                        s,
                        manageSubscriptionUri(subscription.state),
                      ),
                      icon: const Icon(Icons.open_in_new),
                      label: Text(s.manageSubscription),
                    ),
                  ],
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.deleteAccountCta),
            ),
          ],
        );
      },
    );
  }
}
