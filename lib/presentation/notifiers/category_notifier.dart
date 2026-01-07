import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/transaction_repository.dart';

/// State notifier for managing categories
class CategoryNotifier extends StateNotifier<AsyncValue<List<Category>>> {
  final CategoryRepository _repository;
  final TransactionRepository _transactionRepository;

  CategoryNotifier(this._repository, this._transactionRepository) 
      : super(const AsyncValue.loading()) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    state = const AsyncValue.loading();
    try {
      print('Loading categories...');
      final categories = await _repository.getAllCategories();
      print('Loaded ${categories.length} categories');
      for (var cat in categories) {
        print('  - ${cat.name} (${cat.isIncome ? "Thu nhập" : "Chi tiêu"})');
      }
      state = AsyncValue.data(categories);
    } catch (e, stack) {
      print('Error loading categories: $e');
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> loadCategoriesByType(bool isIncome) async {
    state = const AsyncValue.loading();
    try {
      final categories = await _repository.getCategoriesByType(isIncome);
      state = AsyncValue.data(categories);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<String> addCategory(String name, int iconCodePoint, int colorValue, bool isIncome) async {
    try {
      final exists = await _repository.existsByName(name, isIncome);
      if (exists) {
        throw Exception('Danh mục đã tồn tại, hãy dùng tên khác');
      }
      print('Adding category: $name');
      await _repository.createCategory(name, iconCodePoint, colorValue, isIncome);
      print('Category added, reloading...');
      await loadCategories(); // Reload categories after adding
      print('Categories reloaded');
      return 'Đã thêm danh mục mới';
    } catch (e, stack) {
      print('Error adding category: $e');
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<String> updateCategory(String id, String name, int iconCodePoint, int colorValue, bool isIncome) async {
    try {
      await _repository.updateCategory(id, name, iconCodePoint, colorValue, isIncome);
      await loadCategories(); // Reload categories after updating
      return 'Đã cập nhật danh mục';
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  /// Kiểm tra nhanh xem danh mục có đang được sử dụng trong giao dịch không
  Future<bool> canDeleteCategory(String id) async {
    final isInUse = await _transactionRepository.isCategoryInUse(id);
    return !isInUse;
  }

  Future<String> deleteCategory(String id) async {
    try {
      await _repository.deleteCategory(id);
      await loadCategories(); // Reload categories after deleting
      return 'Đã xóa danh mục';
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

/// Provider for CategoryNotifier
final categoryNotifierProvider =
    StateNotifierProvider<CategoryNotifier, AsyncValue<List<Category>>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  final transactionRepository = ref.watch(transactionRepositoryProvider);
  return CategoryNotifier(repository, transactionRepository);
});

/// Provider for categories list (from notifier)
final categoriesProvider = Provider<AsyncValue<List<Category>>>((ref) {
  return ref.watch(categoryNotifierProvider);
});

/// Provider for expense categories
final expenseCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getCategoriesByType(false);
});

/// Provider for income categories
final incomeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getCategoriesByType(true);
});
