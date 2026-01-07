import '../entities/category.dart';

/// Repository interface for Category operations
abstract class CategoryRepository {
  Future<List<Category>> getAllCategories();
  Future<List<Category>> getCategoriesByType(bool isIncome);
  Future<Category> getCategoryById(String id);
  Future<bool> existsByName(String name, bool isIncome);
  Future<void> createCategory(String name, int iconCodePoint, int colorValue, bool isIncome);
  Future<void> updateCategory(String id, String name, int iconCodePoint, int colorValue, bool isIncome);
  Future<void> deleteCategory(String id);
}
