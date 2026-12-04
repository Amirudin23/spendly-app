import '../../transactions/data/transaction_model.dart';
import 'dashboard_summary.dart';

const dashboardIncomeType = 'income';
const dashboardExpenseType = 'expense';

DashboardSummary aggregateTransactions(Iterable<Transaction> transactions) {
  var totalIncome = 0;
  var totalExpense = 0;
  final categoryAmounts = <(String, String, String), int>{};

  for (final transaction in transactions) {
    if (transaction.type != dashboardIncomeType &&
        transaction.type != dashboardExpenseType) {
      continue;
    }

    if (transaction.type == dashboardIncomeType) {
      totalIncome += transaction.amount;
    } else {
      totalExpense += transaction.amount;
    }

    final key = (
      transaction.type,
      transaction.categoryId,
      transaction.categoryName,
    );
    categoryAmounts.update(
      key,
      (amount) => amount + transaction.amount,
      ifAbsent: () => transaction.amount,
    );
  }

  final categoryTotals = categoryAmounts.entries.map((entry) {
    final (type, categoryId, categoryName) = entry.key;
    final typeTotal = type == dashboardIncomeType ? totalIncome : totalExpense;
    return CategoryTransactionTotal(
      categoryId: categoryId,
      categoryName: categoryName,
      type: type,
      amount: entry.value,
      percentage: typeTotal == 0 ? 0 : entry.value / typeTotal,
    );
  }).toList()
    ..sort((first, second) {
      final amountOrder = second.amount.compareTo(first.amount);
      if (amountOrder != 0) return amountOrder;
      final nameOrder = first.categoryName.compareTo(second.categoryName);
      if (nameOrder != 0) return nameOrder;
      return first.type.compareTo(second.type);
    });

  return DashboardSummary(
    totalIncome: totalIncome,
    totalExpense: totalExpense,
    categoryTotals: List.unmodifiable(categoryTotals),
  );
}
