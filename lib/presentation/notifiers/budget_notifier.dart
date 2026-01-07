import 'package:expensetracker/presentation/notifiers/transaction_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';

/// State notifier for managing budgets
class BudgetNotifier extends StateNotifier<AsyncValue<List<Budget>>> {
  final BudgetRepository _repository;

  BudgetNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadBudgets();
  }

  Future<void> loadBudgets() async {
    state = const AsyncValue.loading();
    try {
      final budgets = await _repository.getAllBudgets();
      state = AsyncValue.data(budgets);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Thêm ngân sách; nếu đã tồn tại cùng danh mục/tháng/năm thì cộng dồn vào ngân sách hiện có.
  /// Trả về true nếu đã cộng dồn, false nếu tạo mới.
  Future<bool> addBudget(Budget budget) async {
    try {
      final existing = await _repository.getBudgetByCategoryAndMonth(
        budget.categoryId,
        budget.month,
        budget.year,
      );

      if (existing != null) {
        final merged = existing.copyWith(amount: existing.amount + budget.amount);
        await _repository.updateBudget(merged);
        await loadBudgets();
        return true; // merged
      }

      await _repository.createBudget(budget);
      await loadBudgets();
      return false; // created new
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> updateBudget(Budget budget) async {
    try {
      await _repository.updateBudget(budget);
      await loadBudgets();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _repository.deleteBudget(id);
      await loadBudgets();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> loadBudgetsByMonth(int month, int year) async {
    state = const AsyncValue.loading();
    try {
      final budgets = await _repository.getBudgetsByMonth(month, year);
      state = AsyncValue.data(budgets);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

/// Provider for BudgetNotifier
final budgetNotifierProvider =
    StateNotifierProvider<BudgetNotifier, AsyncValue<List<Budget>>>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return BudgetNotifier(repository);
});

/// Provider for current month budgets
final currentMonthBudgetsProvider = FutureProvider<List<Budget>>((ref) async {
  // Watch budgetNotifierProvider to refresh when budgets change
  ref.watch(budgetNotifierProvider);
  
  final repository = ref.watch(budgetRepositoryProvider);
  final now = DateTime.now();
  return repository.getBudgetsByMonth(now.month, now.year);
});

/// Model for budget progress
class BudgetProgress {
  final Budget budget;
  final double spent;
  final double percentage;
  final BudgetStatus status;

  BudgetProgress({
    required this.budget,
    required this.spent,
    required this.percentage,
    required this.status,
  });

  double get remaining => budget.amount - spent;
}

enum BudgetStatus {
  safe,      // < 70%
  warning,   // 70-100%
  exceeded;  // > 100%
}

/// Provider for budget progress with spent amount
final budgetProgressProvider = FutureProvider.family<List<BudgetProgress>, DateTime>((ref, date) async {
  // Watch transactionNotifierProvider to refresh when transactions change
  ref.watch(transactionNotifierProvider);
  
  final budgetRepository = ref.watch(budgetRepositoryProvider);
  final transactionRepository = ref.watch(transactionRepositoryProvider);

  final budgets = await budgetRepository.getBudgetsByMonth(date.month, date.year);
  final List<BudgetProgress> progressList = [];

  for (final budget in budgets) {
    final spent = await transactionRepository.getExpenseByCategoryAndMonth(
      budget.categoryId,
      date.month,
      date.year,
    );

    final percentage = (spent / budget.amount) * 100;
    BudgetStatus status;

    if (percentage > 100) {
      status = BudgetStatus.exceeded;
    } else if (percentage >= 70) {
      status = BudgetStatus.warning;
    } else {
      status = BudgetStatus.safe;
    }

    progressList.add(BudgetProgress(
      budget: budget,
      spent: spent,
      percentage: percentage,
      status: status,
    ));
  }

  // Sort by status priority (exceeded > warning > safe)
  progressList.sort((a, b) => b.status.index.compareTo(a.status.index));
  return progressList;
});