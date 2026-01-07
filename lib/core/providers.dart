import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database/database.dart';
// Import các file Repository Implementation đã tạo
import '../data/repositories/category_repository_impl.dart';
import '../data/repositories/transaction_repository_impl.dart';
import '../data/repositories/budget_repository_impl.dart';
// Import các Interface (Domain layer)
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import '../domain/repositories/budget_repository.dart';

/// Provider cho AppDatabase. 
/// Lưu ý: Chúng ta ném lỗi UnimplementedError vì giá trị thật 
/// sẽ được cung cấp từ main.dart thông qua override.
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('Database must be initialized in main() and overridden via ProviderScope');
});

/// Provider cho CategoryRepository
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  // Lấy instance database đã được override từ main
  final db = ref.watch(databaseProvider);
  return CategoryRepositoryImpl(db);
});

/// Provider cho TransactionRepository
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TransactionRepositoryImpl(db);
});

/// Provider cho BudgetRepository
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return BudgetRepositoryImpl(db);
});