import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/fallback_store.dart';
import '../../../shared/models/account_model.dart';

class AccountRepository {
  AccountRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<AccountModel>> getAccounts() async {
    try {
      final response = await _apiClient.get('/accounts') as List<dynamic>;
      return response
          .map((item) => AccountModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        return FallbackStore.instance.accounts();
      }
      rethrow;
    }
  }

  Future<AccountModel> createAccount(AccountModel account) async {
    try {
      final response =
          await _apiClient.post(
                '/accounts',
                data: {
                  'name': account.name,
                  'account_type': account.accountType,
                  'currency_code': account.currencyCode,
                  'opening_balance_cents': account.openingBalanceCents,
                  'current_balance_cents': account.currentBalanceCents,
                  'is_archived': account.isArchived,
                },
              )
              as Map<String, dynamic>;
      return AccountModel.fromJson(response);
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        return FallbackStore.instance.createAccount(account);
      }
      rethrow;
    }
  }

  Future<AccountModel> updateAccount(AccountModel account) async {
    try {
      final response =
          await _apiClient.patch(
                '/accounts/${account.id}',
                data: {
                  'name': account.name,
                  'account_type': account.accountType,
                  'currency_code': account.currencyCode,
                  'opening_balance_cents': account.openingBalanceCents,
                  'current_balance_cents': account.currentBalanceCents,
                  'is_archived': account.isArchived,
                },
              )
              as Map<String, dynamic>;
      return AccountModel.fromJson(response);
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        return FallbackStore.instance.updateAccount(account);
      }
      rethrow;
    }
  }

  Future<void> archiveAccount(String accountId) async {
    try {
      await _apiClient.delete('/accounts/$accountId');
    } on ApiException catch (error) {
      if (!(AppConfig.enableOfflineFallback && error.isNetworkError)) {
        rethrow;
      }
    }
    FallbackStore.instance.archiveAccount(accountId);
  }
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(ref.watch(apiClientProvider)),
);
