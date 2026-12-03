import 'transaction_model.dart';

class DailyTransactionGroup {
  DailyTransactionGroup({
    required this.date,
    required List<Transaction> transactions,
    required this.incomeTotal,
    required this.expenseTotal,
  }) : transactions = List.unmodifiable(transactions);

  final DateTime date;
  final List<Transaction> transactions;
  final int incomeTotal;
  final int expenseTotal;

  int get netTotal => incomeTotal - expenseTotal;
}
