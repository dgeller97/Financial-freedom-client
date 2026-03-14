import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../shared/models/transaction_model.dart';
import '../../accounts/domain/account_controller.dart';
import '../../categories/domain/category_provider.dart';
import '../domain/transaction_controller.dart';

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({super.key, this.transactionId});

  final String? transactionId;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  final _payeeController = TextEditingController();
  final _amountController = TextEditingController(text: '0.00');
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _accountId;
  String? _categoryId;
  String _direction = 'expense';
  DateTime _transactionDate = DateTime.now();
  bool _isCleared = false;
  bool _isReconciled = false;
  bool _seeded = false;

  @override
  void dispose() {
    _payeeController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts =
        ref.watch(accountControllerProvider).valueOrNull ?? const [];
    final categoryBundle = ref.watch(categoryBundleProvider).valueOrNull;
    final existing = widget.transactionId == null
        ? null
        : ref.watch(transactionByIdProvider(widget.transactionId!));

    if (!_seeded && existing != null) {
      _seeded = true;
      _payeeController.text = existing.payee;
      _amountController.text = (existing.amountCents / 100).toStringAsFixed(2);
      _notesController.text = existing.notes;
      _accountId = existing.accountId;
      _categoryId = existing.categoryId;
      _direction = existing.direction;
      _transactionDate = existing.transactionDate;
      _isCleared = existing.isCleared;
      _isReconciled = existing.isReconciled;
    } else if (!_seeded && accounts.isNotEmpty) {
      _seeded = true;
      _accountId = accounts.first.id;
      _categoryId = categoryBundle?.categories.firstOrNull?.id;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transactionId == null ? 'Add transaction' : 'Edit transaction',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _accountId,
                  decoration: const InputDecoration(labelText: 'Account'),
                  items: accounts
                      .map(
                        (account) => DropdownMenuItem(
                          value: account.id,
                          child: Text(account.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _accountId = value),
                  validator: (value) =>
                      value == null ? 'Select an account' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: (categoryBundle?.categories ?? const [])
                      .map(
                        (category) => DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _categoryId = value),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _direction,
                  decoration: const InputDecoration(labelText: 'Direction'),
                  items: const [
                    DropdownMenuItem(value: 'expense', child: Text('Expense')),
                    DropdownMenuItem(value: 'income', child: Text('Income')),
                  ],
                  onChanged: (value) =>
                      setState(() => _direction = value ?? 'expense'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _payeeController,
                  decoration: const InputDecoration(labelText: 'Payee'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Enter a payee'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(labelText: 'Amount'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) => double.tryParse(value ?? '') == null
                      ? 'Enter a number'
                      : null,
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Transaction date'),
                  subtitle: Text(AppDateFormatter.short(_transactionDate)),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  maxLines: 3,
                ),
                SwitchListTile(
                  value: _isCleared,
                  onChanged: (value) => setState(() => _isCleared = value),
                  title: const Text('Cleared'),
                ),
                SwitchListTile(
                  value: _isReconciled,
                  onChanged: (value) => setState(() => _isReconciled = value),
                  title: const Text('Reconciled'),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save transaction'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _transactionDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amountCents = (double.parse(_amountController.text.trim()) * 100)
        .round();
    final existing = widget.transactionId == null
        ? null
        : ref.read(transactionByIdProvider(widget.transactionId!));
    final transaction = TransactionModel(
      id: existing?.id ?? '',
      accountId: _accountId!,
      categoryId: _categoryId,
      amountCents: amountCents,
      direction: _direction,
      transactionDate: _transactionDate,
      payee: _payeeController.text.trim(),
      notes: _notesController.text.trim(),
      isCleared: _isCleared,
      isReconciled: _isReconciled,
    );

    await ref.read(transactionControllerProvider.notifier).save(transaction);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
