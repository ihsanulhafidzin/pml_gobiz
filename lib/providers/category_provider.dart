import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/category_model.dart';

const _uuid = Uuid();

class CategoryNotifier extends StateNotifier<List<CategoryModel>> {
  CategoryNotifier()
      : super([
          // Starting with the predefined categories
          CategoryModel(id: _uuid.v4(), name: 'Makanan Berat'),
          CategoryModel(id: _uuid.v4(), name: 'Makanan Ringan / Snack'),
          CategoryModel(id: _uuid.v4(), name: 'Minuman'),
        ]);

  void addCategory(String name) {
    final newCategory = CategoryModel(id: _uuid.v4(), name: name);
    state = [...state, newCategory];
  }

  void removeCategory(String id) {
    state = state.where((category) => category.id != id).toList();
  }
}

final categoryProvider =
    StateNotifierProvider<CategoryNotifier, List<CategoryModel>>((ref) {
  return CategoryNotifier();
});
