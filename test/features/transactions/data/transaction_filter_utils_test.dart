import 'package:finance_app/features/categories/data/category_model.dart';
import 'package:finance_app/features/transactions/data/transaction_filter.dart';
import 'package:finance_app/features/transactions/data/transaction_filter_summary.dart';
import 'package:finance_app/features/transactions/data/transaction_filter_utils.dart';
import 'package:finance_app/features/transactions/data/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final food = _transaction(
    description: 'Latte pagi',
    categoryId: 'food',
    categoryName: 'Makanan & Minuman',
    amount: 145000,
  );
  final incomeOther = _transaction(
    type: 'income',
    categoryId: 'income_other',
    categoryName: 'Lainnya',
    amount: 45000,
  );
  final expenseOther = _transaction(
    categoryId: 'expense_other',
    categoryName: 'Lainnya',
    amount: 12000,
  );

  group('matchesKeyword', () {
    test('matches case insensitively and requires all words in any order', () {
      expect(matchesKeyword(food, 'LATTE PAGI'), isTrue);
      expect(matchesKeyword(food, 'pagi latte'), isTrue);
      expect(matchesKeyword(food, 'latte malam'), isFalse);
    });

    test('matches category name, digit substrings, and blank keywords', () {
      expect(matchesKeyword(food, 'minuman'), isTrue);
      expect(matchesKeyword(food, '45'), isTrue);
      expect(matchesKeyword(food, '   '), isTrue);
      expect(matchesKeyword(food, ''), isTrue);
    });
  });

  group('filterTransactions', () {
    final transactions = [food, incomeOther, expenseOther];

    test('returns all items when inactive and applies category only', () {
      expect(
        filterTransactions(transactions, TransactionFilter.none),
        transactions,
      );
      expect(
        filterTransactions(
          transactions,
          const TransactionFilter(categoryIds: {'food'}),
        ),
        [food],
      );
      expect(
        filterTransactions(
          transactions,
          const TransactionFilter(keyword: '  '),
        ),
        transactions,
      );
    });

    test('combines category and keyword with AND, by category ID', () {
      expect(
        filterTransactions(
          transactions,
          const TransactionFilter(
            categoryIds: {'food', 'income_other'},
            keyword: '45',
          ),
        ),
        [food, incomeOther],
      );
      expect(
        filterTransactions(
          transactions,
          const TransactionFilter(categoryIds: {'income_other'}),
        ),
        [incomeOther],
      );
    });
  });

  test(
    'buildFilterOptions adds orphan categories once and orders defaults first',
    () {
      final master = [
        const Category(
          id: 'default_expense_food',
          name: 'Makanan',
          type: 'expense',
          isDefault: true,
        ),
        const Category(
          id: 'custom_z',
          name: 'Zebra',
          type: 'expense',
          isDefault: false,
        ),
      ];
      final options = buildFilterOptions(
        masterCategories: master,
        sourceTransactions: [
          _transaction(categoryId: 'orphan_b', categoryName: 'Beta'),
          _transaction(categoryId: 'custom_z', categoryName: 'Nama lama'),
          incomeOther,
          expenseOther,
        ],
      );

      expect(options.map((item) => item.id).toList(), [
        'default_expense_food',
        'orphan_b',
        'expense_other',
        'custom_z',
        'income_other',
      ]);
      expect(options.where((item) => item.id == 'custom_z'), hasLength(1));
      expect(options.where((item) => item.name == 'Lainnya'), hasLength(2));
    },
  );

  test(
    'summarizes filtered items and returns zero totals for empty results',
    () {
      final summary = summarizeFilteredTransactions([food, incomeOther]);
      expect(summary.transactionCount, 2);
      expect(summary.totalIncome, 45000);
      expect(summary.totalExpense, 145000);

      final empty = summarizeFilteredTransactions(const []);
      expect(empty.transactionCount, 0);
      expect(empty.totalIncome, 0);
      expect(empty.totalExpense, 0);
    },
  );
}

Transaction _transaction({
  String description = '',
  String type = 'expense',
  int amount = 1000,
  String categoryId = 'category',
  String categoryName = 'Kategori',
}) => Transaction(
  date: DateTime(2026, 12, 1),
  description: description,
  type: type,
  amount: amount,
  categoryId: categoryId,
  categoryName: categoryName,
);
