class BudgetRowModel {
  const BudgetRowModel({
    required this.groupName,
    required this.categoryName,
    required this.assignedCents,
    required this.spentCents,
    required this.remainingCents,
  });

  final String groupName;
  final String categoryName;
  final int assignedCents;
  final int spentCents;
  final int remainingCents;
}
