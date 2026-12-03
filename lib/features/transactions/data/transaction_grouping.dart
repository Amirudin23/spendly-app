import '../../../core/utils/date_utils.dart';
import 'daily_transaction_group.dart';
import 'transaction_model.dart';

List<DailyTransactionGroup> groupTransactionsByDay(
  Iterable<Transaction> transactions,
) {
  final transactionsByDate = <DateTime, List<Transaction>>{};

  for (final transaction in transactions) {
    final date = normalizeDate(transaction.date);
    transactionsByDate.putIfAbsent(date, () => []).add(transaction);
  }

  final groups = transactionsByDate.entries.map((entry) {
    var incomeTotal = 0;
    var expenseTotal = 0;

    for (final transaction in entry.value) {
      if (transaction.type == 'income') {
        incomeTotal += transaction.amount;
      } else if (transaction.type == 'expense') {
        expenseTotal += transaction.amount;
      }
    }

    return DailyTransactionGroup(
      date: entry.key,
      transactions: entry.value,
      incomeTotal: incomeTotal,
      expenseTotal: expenseTotal,
    );
  }).toList();

  groups.sort((first, second) => second.date.compareTo(first.date));
  return List.unmodifiable(groups);
}
