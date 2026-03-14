class AccountModel {
  const AccountModel({
    required this.id,
    required this.name,
    required this.accountType,
    required this.currencyCode,
    required this.openingBalanceCents,
    required this.currentBalanceCents,
    required this.isArchived,
  });

  final String id;
  final String name;
  final String accountType;
  final String currencyCode;
  final int openingBalanceCents;
  final int currentBalanceCents;
  final bool isArchived;

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'].toString(),
      name: json['name'].toString(),
      accountType: (json['accountType'] ?? json['account_type']).toString(),
      currencyCode: (json['currencyCode'] ?? json['currency_code'] ?? 'USD')
          .toString(),
      openingBalanceCents:
          (json['openingBalanceCents'] ?? json['opening_balance_cents'] ?? 0)
              as int,
      currentBalanceCents:
          (json['currentBalanceCents'] ?? json['current_balance_cents'] ?? 0)
              as int,
      isArchived: (json['isArchived'] ?? json['is_archived'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'accountType': accountType,
    'currencyCode': currencyCode,
    'openingBalanceCents': openingBalanceCents,
    'currentBalanceCents': currentBalanceCents,
    'isArchived': isArchived,
  };

  AccountModel copyWith({
    String? id,
    String? name,
    String? accountType,
    String? currencyCode,
    int? openingBalanceCents,
    int? currentBalanceCents,
    bool? isArchived,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      accountType: accountType ?? this.accountType,
      currencyCode: currencyCode ?? this.currencyCode,
      openingBalanceCents: openingBalanceCents ?? this.openingBalanceCents,
      currentBalanceCents: currentBalanceCents ?? this.currentBalanceCents,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
