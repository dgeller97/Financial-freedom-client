import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/account_model.dart';
import '../data/account_repository.dart';

class AccountController extends AsyncNotifier<List<AccountModel>> {
  @override
  Future<List<AccountModel>> build() {
    return ref.read(accountRepositoryProvider).getAccounts();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(accountRepositoryProvider).getAccounts(),
    );
  }

  Future<void> save(AccountModel account) async {
    final repository = ref.read(accountRepositoryProvider);
    if (account.id.isEmpty) {
      await repository.createAccount(account);
    } else {
      await repository.updateAccount(account);
    }
    await refresh();
  }

  Future<void> archive(String accountId) async {
    await ref.read(accountRepositoryProvider).archiveAccount(accountId);
    await refresh();
  }
}

final accountControllerProvider =
    AsyncNotifierProvider<AccountController, List<AccountModel>>(
      AccountController.new,
    );

final accountByIdProvider = Provider.family<AccountModel?, String>((
  ref,
  accountId,
) {
  final accounts =
      ref.watch(accountControllerProvider).valueOrNull ??
      const <AccountModel>[];
  for (final account in accounts) {
    if (account.id == accountId) {
      return account;
    }
  }
  return null;
});
