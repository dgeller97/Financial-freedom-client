import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/error_state_widget.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../domain/account_controller.dart';

class AccountsPage extends ConsumerWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsState = ref.watch(accountControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      body: accountsState.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return EmptyStateWidget(
              title: 'No accounts yet',
              message:
                  'Create your first manual account to start tracking transactions.',
              action: FilledButton(
                onPressed: () => context.go('/app/accounts/new'),
                child: const Text('Add account'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(accountControllerProvider.notifier).refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: accounts.length,
              itemBuilder: (context, index) {
                final account = accounts[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(account.name),
                    subtitle: Text(
                      '${account.accountType} • ${account.currencyCode}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.format(
                                account.currentBalanceCents,
                                currencyCode: account.currencyCode,
                              ),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (account.isArchived)
                              Text(
                                'Archived',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                              ),
                          ],
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              context.go('/app/accounts/edit/${account.id}');
                            } else if (value == 'archive') {
                              await ref
                                  .read(accountControllerProvider.notifier)
                                  .archive(account.id);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                              value: 'archive',
                              child: Text('Archive'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
        error: (error, _) => ErrorStateWidget(
          message: error.toString(),
          onRetry: () => ref.read(accountControllerProvider.notifier).refresh(),
        ),
        loading: () => const LoadingIndicator(label: 'Loading accounts...'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/app/accounts/new'),
        icon: const Icon(Icons.add),
        label: const Text('Account'),
      ),
    );
  }
}
