import '../../shared/models/account_model.dart';
import '../../shared/models/app_user.dart';
import '../../shared/models/category_bundle.dart';
import '../../shared/models/category_group_model.dart';
import '../../shared/models/category_model.dart';
import '../../shared/models/transaction_model.dart';

class FallbackStore {
  FallbackStore._();

  static final instance = FallbackStore._();

  AppUser user = const AppUser(
    id: 'local-user',
    email: 'demo@financialfreedom.dev',
  );

  final List<CategoryGroupModel> _groups = const [
    CategoryGroupModel(id: 'group-income', name: 'Income', sortOrder: 0),
    CategoryGroupModel(id: 'group-bills', name: 'Bills', sortOrder: 1),
    CategoryGroupModel(id: 'group-daily', name: 'Daily Spending', sortOrder: 2),
    CategoryGroupModel(id: 'group-savings', name: 'Savings', sortOrder: 3),
    CategoryGroupModel(id: 'group-debt', name: 'Debt', sortOrder: 4),
  ];

  late final List<CategoryModel> _categories = [
    const CategoryModel(
      id: 'cat-paycheck',
      categoryGroupId: 'group-income',
      name: 'Paycheck',
      kind: 'income',
    ),
    const CategoryModel(
      id: 'cat-rent',
      categoryGroupId: 'group-bills',
      name: 'Rent',
      kind: 'expense',
    ),
    const CategoryModel(
      id: 'cat-groceries',
      categoryGroupId: 'group-daily',
      name: 'Groceries',
      kind: 'expense',
    ),
    const CategoryModel(
      id: 'cat-dining',
      categoryGroupId: 'group-daily',
      name: 'Dining Out',
      kind: 'expense',
    ),
    const CategoryModel(
      id: 'cat-gas',
      categoryGroupId: 'group-daily',
      name: 'Gas',
      kind: 'expense',
    ),
    const CategoryModel(
      id: 'cat-shopping',
      categoryGroupId: 'group-daily',
      name: 'Shopping',
      kind: 'expense',
    ),
    const CategoryModel(
      id: 'cat-emergency',
      categoryGroupId: 'group-savings',
      name: 'Emergency Fund',
      kind: 'savings',
    ),
    const CategoryModel(
      id: 'cat-credit-card',
      categoryGroupId: 'group-debt',
      name: 'Credit Card Payment',
      kind: 'debt_payment',
    ),
  ];

  final List<AccountModel> _accounts = [
    const AccountModel(
      id: 'account-checking',
      name: 'Everyday Checking',
      accountType: 'checking',
      currencyCode: 'USD',
      openingBalanceCents: 250000,
      currentBalanceCents: 250000,
      isArchived: false,
    ),
    const AccountModel(
      id: 'account-cash',
      name: 'Cash Wallet',
      accountType: 'cash',
      currencyCode: 'USD',
      openingBalanceCents: 8000,
      currentBalanceCents: 8000,
      isArchived: false,
    ),
  ];

  late final List<TransactionModel> _transactions = [
    TransactionModel(
      id: 'txn-paycheck',
      accountId: 'account-checking',
      categoryId: 'cat-paycheck',
      amountCents: 450000,
      direction: 'income',
      transactionDate: DateTime.now().subtract(const Duration(days: 7)),
      payee: 'Employer',
      notes: 'Monthly paycheck',
      isCleared: true,
      isReconciled: false,
    ),
    TransactionModel(
      id: 'txn-grocery',
      accountId: 'account-checking',
      categoryId: 'cat-groceries',
      amountCents: 4825,
      direction: 'expense',
      transactionDate: DateTime.now().subtract(const Duration(days: 2)),
      payee: 'Corner Market',
      notes: 'Weekly groceries',
      isCleared: true,
      isReconciled: false,
    ),
    TransactionModel(
      id: 'txn-dining',
      accountId: 'account-cash',
      categoryId: 'cat-dining',
      amountCents: 1800,
      direction: 'expense',
      transactionDate: DateTime.now().subtract(const Duration(days: 1)),
      payee: 'Neighborhood Cafe',
      notes: 'Lunch',
      isCleared: false,
      isReconciled: false,
    ),
  ];

  AppUser login(String email) {
    user = AppUser(id: user.id, email: email);
    return user;
  }

  CategoryBundle categoryBundle() => CategoryBundle(
    groups: List.unmodifiable(_groups),
    categories: List.unmodifiable(_categories),
  );

  List<AccountModel> accounts() {
    _recalculateBalances();
    return List.unmodifiable(_accounts);
  }

  List<TransactionModel> transactions() => List.unmodifiable(
    [..._transactions]
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate)),
  );

  AccountModel createAccount(AccountModel account) {
    final created = account.copyWith(id: _nextId('account'));
    _accounts.add(created);
    return created;
  }

  AccountModel updateAccount(AccountModel account) {
    final index = _accounts.indexWhere((item) => item.id == account.id);
    _accounts[index] = account;
    return account;
  }

  void archiveAccount(String accountId) {
    final index = _accounts.indexWhere((item) => item.id == accountId);
    if (index >= 0) {
      _accounts[index] = _accounts[index].copyWith(isArchived: true);
    }
  }

  TransactionModel createTransaction(TransactionModel transaction) {
    final created = transaction.copyWith(id: _nextId('txn'));
    _transactions.add(created);
    _recalculateBalances();
    return created;
  }

  TransactionModel updateTransaction(TransactionModel transaction) {
    final index = _transactions.indexWhere((item) => item.id == transaction.id);
    _transactions[index] = transaction;
    _recalculateBalances();
    return transaction;
  }

  void deleteTransaction(String transactionId) {
    _transactions.removeWhere((item) => item.id == transactionId);
    _recalculateBalances();
  }

  void _recalculateBalances() {
    for (var i = 0; i < _accounts.length; i++) {
      final account = _accounts[i];
      var balance = account.openingBalanceCents;
      for (final transaction in _transactions.where(
        (item) => item.accountId == account.id,
      )) {
        balance += transaction.direction == 'income'
            ? transaction.amountCents
            : -transaction.amountCents;
      }
      _accounts[i] = account.copyWith(currentBalanceCents: balance);
    }
  }

  String _nextId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';
}
