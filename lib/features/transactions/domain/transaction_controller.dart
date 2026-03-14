import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/transaction_model.dart';
import '../../accounts/domain/account_controller.dart';
import '../data/transaction_repository.dart';

class TransactionController extends AsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() {
    return ref.read(transactionRepositoryProvider).getTransactions();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(transactionRepositoryProvider).getTransactions(),
    );
  }

  Future<void> save(TransactionModel transaction) async {
    final repository = ref.read(transactionRepositoryProvider);
    if (transaction.id.isEmpty) {
      await repository.createTransaction(transaction);
    } else {
      await repository.updateTransaction(transaction);
    }
    await refresh();
    ref.invalidate(accountControllerProvider);
  }

  Future<void> remove(String transactionId) async {
    await ref
        .read(transactionRepositoryProvider)
        .deleteTransaction(transactionId);
    await refresh();
    ref.invalidate(accountControllerProvider);
  }
}

final transactionControllerProvider =
    AsyncNotifierProvider<TransactionController, List<TransactionModel>>(
      TransactionController.new,
    );

final transactionByIdProvider = Provider.family<TransactionModel?, String>((
  ref,
  transactionId,
) {
  final transactions =
      ref.watch(transactionControllerProvider).valueOrNull ??
      const <TransactionModel>[];
  for (final transaction in transactions) {
    if (transaction.id == transactionId) {
      return transaction;
    }
  }
  return null;
});
