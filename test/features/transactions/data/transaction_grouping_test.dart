import 'package:finance_app/features/transactions/data/transaction_grouping.dart';
import 'package:finance_app/features/transactions/data/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('groupTransactionsByDay', () {
    test(
      'groups by local day, sorts days descending, and calculates net totals',
      () {
        final transactions = [
          Transaction(
            date: DateTime(2026, 7, 10, 8),
            description: '',
            type: 'income',
            amount: 100000,
            categoryId: 'default_income_salary',
            categoryName: 'Gaji',
          ),
          Transaction(
            date: DateTime(2026, 7, 11, 9),
            description: '',
            type: 'expense',
            amount: 25000,
            categoryId: 'default_expense_food_drink',
            categoryName: 'Makanan & Minuman',
          ),
          Transaction(
            date: DateTime(2026, 7, 10, 18),
            description: '',
            type: 'expense',
            amount: 15000,
            categoryId: 'default_expense_transport',
            categoryName: 'Transportasi',
          ),
        ];

        final groups = groupTransactionsByDay(transactions);

        expect(groups, hasLength(2));
        expect(groups.first.date, DateTime(2026, 7, 11));
        expect(groups.first.netTotal, -25000);
        expect(groups.last.date, DateTime(2026, 7, 10));
        expect(groups.last.transactions, hasLength(2));
        expect(groups.last.incomeTotal, 100000);
        expect(groups.last.expenseTotal, 15000);
        expect(groups.last.netTotal, 85000);
      },
    );

    test('returns an empty list when there are no transactions', () {
      expect(groupTransactionsByDay(const []), isEmpty);
    });
  });
}
