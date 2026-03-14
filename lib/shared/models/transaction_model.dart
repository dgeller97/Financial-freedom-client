class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.accountId,
    required this.categoryId,
    required this.amountCents,
    required this.direction,
    required this.transactionDate,
    required this.payee,
    required this.notes,
    required this.isCleared,
    required this.isReconciled,
  });

  final String id;
  final String accountId;
  final String? categoryId;
  final int amountCents;
  final String direction;
  final DateTime transactionDate;
  final String payee;
  final String notes;
  final bool isCleared;
  final bool isReconciled;

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'].toString(),
      accountId: (json['accountId'] ?? json['account_id']).toString(),
      categoryId: (json['categoryId'] ?? json['category_id'])?.toString(),
      amountCents: (json['amountCents'] ?? json['amount_cents'] ?? 0) as int,
      direction: json['direction'].toString(),
      transactionDate: DateTime.parse(
        (json['transactionDate'] ?? json['transaction_date']).toString(),
      ),
      payee: json['payee'].toString(),
      notes: (json['notes'] ?? '').toString(),
      isCleared: (json['isCleared'] ?? json['is_cleared'] ?? false) as bool,
      isReconciled:
          (json['isReconciled'] ?? json['is_reconciled'] ?? false) as bool,
    );
  }

  TransactionModel copyWith({
    String? id,
    String? accountId,
    String? categoryId,
    int? amountCents,
    String? direction,
    DateTime? transactionDate,
    String? payee,
    String? notes,
    bool? isCleared,
    bool? isReconciled,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      amountCents: amountCents ?? this.amountCents,
      direction: direction ?? this.direction,
      transactionDate: transactionDate ?? this.transactionDate,
      payee: payee ?? this.payee,
      notes: notes ?? this.notes,
      isCleared: isCleared ?? this.isCleared,
      isReconciled: isReconciled ?? this.isReconciled,
    );
  }
}
