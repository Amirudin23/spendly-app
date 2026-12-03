import 'package:finance_app/features/categories/data/category_model.dart';
import 'package:finance_app/features/categories/data/category_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mergeDefaultAndCustomCategories', () {
    test('includes defaults followed by custom categories', () {
      const customCategory = Category(
        id: 'custom_123',
        name: 'Kopi',
        type: expenseCategoryType,
        isDefault: false,
      );

      final categories = mergeDefaultAndCustomCategories([customCategory]);

      expect(categories.first.isDefault, isTrue);
      expect(categories.last, customCategory);
      expect(
        categories.where((category) => category.type == expenseCategoryType),
        hasLength(10),
      );
    });
  });

  group('validateCategoryName', () {
    const categories = [
      Category(
        id: 'default_expense_food_drink',
        name: 'Makanan & Minuman',
        type: expenseCategoryType,
        isDefault: true,
      ),
      Category(
        id: 'default_income_salary',
        name: 'Gaji',
        type: incomeCategoryType,
        isDefault: true,
      ),
    ];

    test('rejects duplicate names without case sensitivity per type', () {
      expect(
        validateCategoryName(
          name: 'MAKANAN & MINUMAN',
          type: expenseCategoryType,
          categories: categories,
        ),
        'Kategori dengan nama tersebut sudah ada.',
      );
    });

    test('allows the same name in a different type', () {
      expect(
        validateCategoryName(
          name: 'Gaji',
          type: expenseCategoryType,
          categories: categories,
        ),
        isNull,
      );
    });
  });
}
