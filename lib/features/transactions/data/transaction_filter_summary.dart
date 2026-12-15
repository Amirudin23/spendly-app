import '../../dashboard/data/dashboard_aggregation.dart';
import 'transaction_model.dart';

class TransactionFilterSummary {
  const TransactionFilterSummary({
    required this.transactionCount,
    required this.totalIncome,
    required this.totalExpense,
  });

  final int transactionCount;
  final int totalIncome;
  final int totalExpense;
}

TransactionFilterSummary summarizeFilteredTransactions(
  Iterable<Transaction> transactions,
) {
  final items = transactions.toList(growable: false);
  final aggregate = aggregateTransactions(items);
  return TransactionFilterSummary(
    transactionCount: items.length,
    totalIncome: aggregate.totalIncome,
    totalExpense: aggregate.totalExpense,
  );
}
