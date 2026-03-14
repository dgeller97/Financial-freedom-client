import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/error_state_widget.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../accounts/domain/account_controller.dart';
import '../../categories/domain/category_provider.dart';
import '../domain/transaction_controller.dart';

class TransactionsPage extends ConsumerWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsState = ref.watch(transactionControllerProvider);
    final accounts =
        ref.watch(accountControllerProvider).valueOrNull ?? const [];
    final categoryBundle = ref.watch(categoryBundleProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: transactionsState.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return EmptyStateWidget(
              title: 'No transactions yet',
              message:
                  'Track inflows and spending manually while the API slice takes shape.',
              action: FilledButton(
                onPressed: () => context.go('/app/transactions/new'),
                child: const Text('Add transaction'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(transactionControllerProvider.notifier).refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final account = accounts
                    .where((item) => item.id == transaction.accountId)
                    .firstOrNull;
                final category = categoryBundle?.categories
                    .where((item) => item.id == transaction.categoryId)
                    .firstOrNull;
                final isIncome = transaction.direction == 'income';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(transaction.payee),
                    subtitle: Text(
                      '${category?.name ?? 'Uncategorized'} • ${account?.name ?? 'Unknown account'}\n'
                      '${AppDateFormatter.short(transaction.transactionDate)}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${isIncome ? '+' : '-'}${CurrencyFormatter.format(transaction.amountCents)}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: isIncome
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              context.go(
                                '/app/transactions/edit/${transaction.id}',
                              );
                            } else if (value == 'delete') {
                              await ref
                                  .read(transactionControllerProvider.notifier)
                                  .remove(transaction.id);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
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
          onRetry: () =>
              ref.read(transactionControllerProvider.notifier).refresh(),
        ),
        loading: () => const LoadingIndicator(label: 'Loading transactions...'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/app/transactions/new'),
        icon: const Icon(Icons.add),
        label: const Text('Transaction'),
      ),
    );
  }
}
