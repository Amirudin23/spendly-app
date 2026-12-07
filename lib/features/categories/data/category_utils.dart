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

String createCustomCategoryId({
  required String name,
  required String type,
  required Iterable<Category> existingCategories,
}) {
  final slug = name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  final baseId = 'customcat_${slug.isEmpty ? 'kategori' : slug}';
  final existingIds = existingCategories.map((category) => category.id).toSet();
  if (!existingIds.contains(baseId)) return baseId;

  final typedId = '${baseId}_$type';
  if (!existingIds.contains(typedId)) return typedId;

  var suffix = 2;
  while (existingIds.contains('${typedId}_$suffix')) {
    suffix++;
  }
  return '${typedId}_$suffix';
}

bool isCustomCategoryId(String id) =>
    id.startsWith('custom_') || id.startsWith('customcat_');
