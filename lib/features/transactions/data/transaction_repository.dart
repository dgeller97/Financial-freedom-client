import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/fallback_store.dart';
import '../../../shared/models/transaction_model.dart';

class TransactionRepository {
  TransactionRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<TransactionModel>> getTransactions() async {
    try {
      final response = await _apiClient.get('/transactions') as List<dynamic>;
      return response
          .map(
            (item) => TransactionModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        return FallbackStore.instance.transactions();
      }
      rethrow;
    }
  }

  Future<TransactionModel> createTransaction(
    TransactionModel transaction,
  ) async {
    try {
      final response =
          await _apiClient.post('/transactions', data: _payload(transaction))
              as Map<String, dynamic>;
      return TransactionModel.fromJson(response);
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        return FallbackStore.instance.createTransaction(transaction);
      }
      rethrow;
    }
  }

  Future<TransactionModel> updateTransaction(
    TransactionModel transaction,
  ) async {
    try {
      final response =
          await _apiClient.patch(
                '/transactions/${transaction.id}',
                data: _payload(transaction),
              )
              as Map<String, dynamic>;
      return TransactionModel.fromJson(response);
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        return FallbackStore.instance.updateTransaction(transaction);
      }
      rethrow;
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _apiClient.delete('/transactions/$transactionId');
    } on ApiException catch (error) {
      if (!(AppConfig.enableOfflineFallback && error.isNetworkError)) {
        rethrow;
      }
    }
    FallbackStore.instance.deleteTransaction(transactionId);
  }

  Map<String, dynamic> _payload(TransactionModel transaction) => {
    'account_id': transaction.accountId,
    'category_id': transaction.categoryId,
    'amount_cents': transaction.amountCents,
    'direction': transaction.direction,
    'transaction_date': transaction.transactionDate.toIso8601String(),
    'payee': transaction.payee,
    'notes': transaction.notes,
    'is_cleared': transaction.isCleared,
    'is_reconciled': transaction.isReconciled,
  };
}

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(apiClientProvider)),
);
