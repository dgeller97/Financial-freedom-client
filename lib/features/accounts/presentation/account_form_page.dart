import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../shared/models/account_model.dart';
import '../domain/account_controller.dart';

class AccountFormPage extends ConsumerStatefulWidget {
  const AccountFormPage({super.key, this.accountId});

  final String? accountId;

  @override
  ConsumerState<AccountFormPage> createState() => _AccountFormPageState();
}

class _AccountFormPageState extends ConsumerState<AccountFormPage> {
  final _nameController = TextEditingController();
  final _openingBalanceController = TextEditingController(text: '0.00');
  final _currencyController = TextEditingController(text: 'USD');
  final _formKey = GlobalKey<FormState>();

  String _accountType = AppConfig.supportedAccountTypes.first;
  bool _seeded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _openingBalanceController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.accountId == null
        ? null
        : ref.watch(accountByIdProvider(widget.accountId!));
    if (!_seeded && existing != null) {
      _seeded = true;
      _nameController.text = existing.name;
      _openingBalanceController.text = (existing.openingBalanceCents / 100)
          .toStringAsFixed(2);
      _currencyController.text = existing.currencyCode;
      _accountType = existing.accountType;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.accountId == null ? 'Add account' : 'Edit account'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Account name'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Enter a name'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _accountType,
                  decoration: const InputDecoration(labelText: 'Account type'),
                  items: AppConfig.supportedAccountTypes
                      .map(
                        (type) =>
                            DropdownMenuItem(value: type, child: Text(type)),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _accountType = value ?? _accountType),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _currencyController,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  validator: (value) => (value == null || value.length != 3)
                      ? 'Use a 3-letter code'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _openingBalanceController,
                  decoration: const InputDecoration(
                    labelText: 'Opening balance',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  validator: (value) => double.tryParse(value ?? '') == null
                      ? 'Enter a number'
                      : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save account'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final cents = ((double.parse(_openingBalanceController.text.trim())) * 100)
        .round();
    final existing = widget.accountId == null
        ? null
        : ref.read(accountByIdProvider(widget.accountId!));
    final account = AccountModel(
      id: existing?.id ?? '',
      name: _nameController.text.trim(),
      accountType: _accountType,
      currencyCode: _currencyController.text.trim().toUpperCase(),
      openingBalanceCents: cents,
      currentBalanceCents: existing?.currentBalanceCents ?? cents,
      isArchived: existing?.isArchived ?? false,
    );

    await ref.read(accountControllerProvider.notifier).save(account);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
