import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../shared/models/budget_row_model.dart';
import '../../categories/domain/category_provider.dart';

class BudgetPage extends ConsumerWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: monthly budgeting
    // TODO: recurring transactions
    // TODO: rules-based categorization
    // TODO: bank sync
    // TODO: subscription detection
    // TODO: AI insights
    // TODO: shared household budgets
    final categoryBundle = ref.watch(categoryBundleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: categoryBundle.when(
        data: (bundle) {
          final rows = <BudgetRowModel>[
            for (final category in bundle.categories)
              BudgetRowModel(
                groupName: bundle.groups
                    .firstWhere((group) => group.id == category.categoryGroupId)
                    .name,
                categoryName: category.name,
                assignedCents: (category.name.length * 3250),
                spentCents: (category.name.length * 1375),
                remainingCents: (category.name.length * 1875),
              ),
          ];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppDateFormatter.monthYear(DateTime.now()),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Placeholder budgeting table for the first manual budgeting slice.',
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'TODO: monthly budgeting\n'
                        'TODO: recurring transactions\n'
                        'TODO: rules-based categorization\n'
                        'TODO: bank sync\n'
                        'TODO: subscription detection\n'
                        'TODO: AI insights\n'
                        'TODO: shared household budgets',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DataTable(
                columns: const [
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Assigned')),
                  DataColumn(label: Text('Spent')),
                  DataColumn(label: Text('Remaining')),
                ],
                rows: rows
                    .map(
                      (row) => DataRow(
                        cells: [
                          DataCell(
                            Text('${row.groupName} / ${row.categoryName}'),
                          ),
                          DataCell(
                            Text(CurrencyFormatter.format(row.assignedCents)),
                          ),
                          DataCell(
                            Text(CurrencyFormatter.format(row.spentCents)),
                          ),
                          DataCell(
                            Text(CurrencyFormatter.format(row.remainingCents)),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ],
          );
        },
        error: (error, _) => Center(child: Text(error.toString())),
        loading: () => const LoadingIndicator(label: 'Building budget view...'),
      ),
    );
  }
}
