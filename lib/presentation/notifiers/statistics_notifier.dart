import 'package:expensetracker/presentation/notifiers/transaction_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../domain/entities/category.dart';

/// Model for expense by category
class ExpenseByCategory {
  final Category category;
  final double amount;
  final double percentage;

  ExpenseByCategory({
    required this.category,
    required this.amount,
    required this.percentage,
  });
}

/// Model for monthly comparison
class MonthlyComparison {
  final int month;
  final int year;
  final double income;
  final double expense;

  MonthlyComparison({
    required this.month,
    required this.year,
    required this.income,
    required this.expense,
  });

  double get balance => income - expense;
}

/// Provider for expense breakdown by category
final expenseBreakdownProvider = FutureProvider.family<List<ExpenseByCategory>, DateTime>((ref, date) async {
  // Watch transactionNotifierProvider to refresh when transactions change
  ref.watch(transactionNotifierProvider);
  
  final transactionRepository = ref.watch(transactionRepositoryProvider);
  final categoryRepository = ref.watch(categoryRepositoryProvider);

  final categories = await categoryRepository.getCategoriesByType(false); // expense categories
  final totalExpense = await transactionRepository.getTotalExpenseByMonth(date.month, date.year);

  if (totalExpense == 0) return [];

  final List<ExpenseByCategory> breakdown = [];
  
  for (final category in categories) {
    final amount = await transactionRepository.getExpenseByCategoryAndMonth(
      category.id,
      date.month,
      date.year,
    );
    
    if (amount > 0) {
      breakdown.add(ExpenseByCategory(
        category: category,
        amount: amount,
        percentage: (amount / totalExpense) * 100,
      ));
    }
  }

  // Sort by amount descending
  breakdown.sort((a, b) => b.amount.compareTo(a.amount));
  return breakdown;
});

/// Provider for monthly comparison (last 6 months)
final monthlyComparisonProvider = FutureProvider<List<MonthlyComparison>>((ref) async {
  // Watch transactionNotifierProvider to refresh when transactions change
  ref.watch(transactionNotifierProvider);
  
  final transactionRepository = ref.watch(transactionRepositoryProvider);
  final now = DateTime.now();
  final List<MonthlyComparison> comparison = [];

  for (int i = 5; i >= 0; i--) {
    final date = DateTime(now.year, now.month - i, 1);
    
    final income = await transactionRepository.getTotalIncomeByMonth(date.month, date.year);
    final expense = await transactionRepository.getTotalExpenseByMonth(date.month, date.year);

    comparison.add(MonthlyComparison(
      month: date.month,
      year: date.year,
      income: income,
      expense: expense,
    ));
  }

  return comparison;
});
