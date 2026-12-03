import '../../../core/constants/default_categories.dart' as defaults;
import 'category_model.dart';

const incomeCategoryType = 'income';
const expenseCategoryType = 'expense';

List<Category> mergeDefaultAndCustomCategories(
  Iterable<Category> customCategories,
) {
  final defaultCategoryModels = defaults.defaultCategories.map(
    Category.fromMap,
  );
  return [...defaultCategoryModels, ...customCategories];
}

String? validateCategoryName({
  required String name,
  required String type,
  required Iterable<Category> categories,
}) {
  final normalizedName = name.trim();
  if (normalizedName.isEmpty) return 'Nama kategori tidak boleh kosong.';
  if (normalizedName.runes.length > 30) {
    return 'Nama kategori maksimal 30 karakter.';
  }
  if (type != incomeCategoryType && type != expenseCategoryType) {
    return 'Tipe kategori tidak valid.';
  }

  final normalizedLowercaseName = normalizedName.toLowerCase();
  final isDuplicate = categories.any(
    (category) =>
        category.type == type &&
        category.name.trim().toLowerCase() == normalizedLowercaseName,
  );
  if (isDuplicate) return 'Kategori dengan nama tersebut sudah ada.';

  return null;
}
