import 'package:finance_app/features/dashboard/data/dashboard_aggregation.dart';
import 'package:finance_app/features/transactions/data/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('aggregateTransactions', () {
    test('calculates totals, balance, and sorted category shares', () {
      final summary = aggregateTransactions([
        _transaction(type: 'income', amount: 100000, categoryId: 'salary'),
        _transaction(type: 'income', amount: 50000, categoryId: 'other-income'),
        _transaction(type: 'expense', amount: 25000, categoryId: 'food'),
        _transaction(type: 'expense', amount: 15000, categoryId: 'transport'),
        _transaction(type: 'expense', amount: 10000, categoryId: 'food'),
      ]);

      expect(summary.totalIncome, 150000);
      expect(summary.totalExpense, 50000);
      expect(summary.balance, 100000);
      expect(summary.categoryTotals.map((item) => item.amount), [
        100000,
        50000,
        35000,
        15000,
      ]);
      expect(summary.totalsForType('expense').first.categoryId, 'food');
      expect(summary.totalsForType('expense').first.percentage, 0.7);
      expect(summary.totalsForType('expense').last.percentage, 0.3);
      expect(summary.totalsForType('income').first.percentage, 2 / 3);
    });

    test('returns zero totals and no category rows for empty input', () {
      final summary = aggregateTransactions(const []);

      expect(summary.totalIncome, 0);
      expect(summary.totalExpense, 0);
      expect(summary.balance, 0);
      expect(summary.categoryTotals, isEmpty);
    });

    test('ignores transactions with an unsupported type', () {
      final summary = aggregateTransactions([
        _transaction(type: 'transfer', amount: 4000, categoryId: 'other'),
      ]);

      expect(summary.totalIncome, 0);
      expect(summary.totalExpense, 0);
      expect(summary.categoryTotals, isEmpty);
    });
  });
}

Transaction _transaction({
  required String type,
  required int amount,
  required String categoryId,
}) {
  return Transaction(
    date: DateTime(2026, 7, 10),
    description: '',
    type: type,
    amount: amount,
    categoryId: categoryId,
    categoryName: categoryId,
  );
}
