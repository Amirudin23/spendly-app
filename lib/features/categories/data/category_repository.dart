import 'package:hive_flutter/hive_flutter.dart';

import 'category_model.dart';
import 'category_utils.dart';

class CategoryRepository {
  CategoryRepository({required this.uid});

  final String uid;
  late final Future<Box<Map>> _box = Hive.openBox<Map>(
    'custom_categories_$uid',
  );

  Future<List<Category>> getCategories() async {
    final box = await _box;
    final customCategories = box.values.map(
      (map) => Category.fromMap(Map<dynamic, dynamic>.from(map)),
    );
    return mergeDefaultAndCustomCategories(customCategories);
  }

  Future<void> addCategory(Category category) async {
    if (category.isDefault || !isCustomCategoryId(category.id)) {
      throw ArgumentError('Hanya kategori custom yang dapat disimpan.');
    }

    final box = await _box;
    await box.put(category.id, category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    if (!isCustomCategoryId(id)) {
      throw ArgumentError('Kategori default tidak dapat dihapus.');
    }

    final box = await _box;
    await box.delete(id);
  }
}
