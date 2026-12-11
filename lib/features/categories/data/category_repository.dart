import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/firestore_paths.dart';
import 'category_model.dart';
import 'category_utils.dart';

class CategoryRepository {
  CategoryRepository({required this.uid, FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _firestore;

  late final CollectionReference<Map<String, dynamic>> _categories = _firestore
      .collection(FirestorePaths.categoriesCollectionPath(uid));
  late final Future<Box<Map>> _legacyBox = Hive.openBox<Map>(
    'custom_categories_$uid',
  );

  Future<List<Category>> getCategories() async {
    final legacyBox = await _legacyBox;
    final legacyCategories = legacyBox.values
        .map((map) => Category.fromMap(Map<dynamic, dynamic>.from(map)))
        .toList();

    try {
      final snapshot = await _categories.get();
      final customCategories = snapshot.docs.map((document) {
        final data = document.data();
        data[FirestoreFields.categoryDocumentId] = document.id;
        return Category.fromMap(data);
      }).toList();
      final remoteIds = customCategories.map((category) => category.id).toSet();
      final categoriesToMigrate = legacyCategories
          .where((category) => !remoteIds.contains(category.id))
          .toList();

      unawaited(_migrateLegacyCategories(legacyBox, categoriesToMigrate));

      return mergeDefaultAndCustomCategories([
        ...customCategories,
        ...legacyCategories.where(
          (category) => !remoteIds.contains(category.id),
        ),
      ]);
    } catch (_) {
      if (legacyCategories.isNotEmpty) {
        return mergeDefaultAndCustomCategories(legacyCategories);
      }
      rethrow;
    }
  }

  Future<void> addCategory(Category category) async {
    if (category.isDefault || !isCustomCategoryId(category.id)) {
      throw ArgumentError('Hanya kategori custom yang dapat disimpan.');
    }

    await _categories.doc(category.id).set(category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    if (!isCustomCategoryId(id)) {
      throw ArgumentError('Kategori default tidak dapat dihapus.');
    }

    await _categories.doc(id).delete();
    final legacyBox = await _legacyBox;
    await legacyBox.delete(id);
  }

  Future<void> _migrateLegacyCategories(
    Box<Map> legacyBox,
    List<Category> categories,
  ) async {
    try {
      if (categories.isNotEmpty) {
        final batch = _firestore.batch();
        for (final category in categories) {
          batch.set(_categories.doc(category.id), category.toMap());
        }
        await batch.commit();
      }
      await legacyBox.clear();
    } catch (_) {
      // Retain the local copy so the migration can be retried later.
    }
  }
}
