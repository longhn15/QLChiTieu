import '../entities/budget.dart';

/// Repository interface for Budget operations
abstract class BudgetRepository {
  Future<List<Budget>> getAllBudgets();
  Future<Budget?> getBudgetByCategoryAndMonth(String categoryId, int month, int year);
  Future<List<Budget>> getBudgetsByMonth(int month, int year);
  Future<void> createBudget(Budget budget);
  Future<void> updateBudget(Budget budget);
  Future<void> deleteBudget(String id);
}
