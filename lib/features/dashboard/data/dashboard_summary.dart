class DashboardSummary {
  const DashboardSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.categoryTotals,
  });

  final int totalIncome;
  final int totalExpense;
  final List<CategoryTransactionTotal> categoryTotals;

  int get balance => totalIncome - totalExpense;

  List<CategoryTransactionTotal> totalsForType(String type) =>
      List.unmodifiable(
        categoryTotals.where((total) => total.type == type),
      );
}

class CategoryTransactionTotal {
  const CategoryTransactionTotal({
    required this.categoryId,
    required this.categoryName,
    required this.type,
    required this.amount,
    required this.percentage,
  });

  final String categoryId;
  final String categoryName;
  final String type;
  final int amount;

  /// Share of all transactions of this type, expressed from 0 to 1.
  final double percentage;
}
