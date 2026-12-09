import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../data/category_model.dart';
import '../data/category_repository.dart';
import '../data/category_utils.dart';

class CategoryProvider extends ChangeNotifier {
  CategoryProvider({required String uid, CategoryRepository? repository})
    : _repository = repository ?? CategoryRepository(uid: uid) {
    unawaited(loadCategories());
  }

  final CategoryRepository _repository;
  List<Category> _categories = [];
  bool _isLoading = false;
  bool _isDisposed = false;
  String? _errorMessage;

  List<Category> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Category> categoriesForType(String type) =>
      List.unmodifiable(_categories.where((category) => category.type == type));

  Future<void> loadCategories() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      _categories = await _repository.getCategories();
    } catch (_) {
      _errorMessage = 'Kategori tidak dapat dimuat. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      _notifyListeners();
    }
  }

  Future<bool> addCategory({required String name, required String type}) async {
    if (_isLoading) return false;

    final validationMessage = validateCategoryName(
      name: name,
      type: type,
      categories: _categories,
    );
    if (validationMessage != null) {
      _errorMessage = validationMessage;
      _notifyListeners();
      return false;
    }

    final category = Category(
      id: createCustomCategoryId(
        name: name,
        type: type,
        existingCategories: _categories,
      ),
      name: name.trim(),
      type: type,
      isDefault: false,
    );

    _isLoading = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      await _repository.addCategory(category);
      _categories = [..._categories, category];
      return true;
    } catch (_) {
      _errorMessage = 'Kategori tidak dapat disimpan. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      _notifyListeners();
    }
  }

  Future<bool> deleteCategory(String id) async {
    if (_isLoading) return false;

    Category? category;
    for (final item in _categories) {
      if (item.id == id) {
        category = item;
        break;
      }
    }

    final categoryToDelete = category;
    if (categoryToDelete == null) {
      _errorMessage = 'Kategori tidak ditemukan.';
      _notifyListeners();
      return false;
    }
    if (categoryToDelete.isDefault) {
      _errorMessage = 'Kategori default tidak dapat dihapus.';
      _notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      await _repository.deleteCategory(id);
      _categories = _categories.where((item) => item.id != id).toList();
      return true;
    } catch (_) {
      _errorMessage = 'Kategori tidak dapat dihapus. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      _notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }
}
