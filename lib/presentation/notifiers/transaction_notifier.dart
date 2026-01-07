import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

/// State notifier for managing transactions
class TransactionNotifier extends StateNotifier<AsyncValue<List<Transaction>>> {
  final TransactionRepository _repository;

  TransactionNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    state = const AsyncValue.loading();
    try {
      final transactions = await _repository.getAllTransactions();
      state = AsyncValue.data(transactions);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _repository.createTransaction(transaction);
      await loadTransactions();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    try {
      await _repository.updateTransaction(transaction);
      await loadTransactions();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _repository.deleteTransaction(id);
      await loadTransactions();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> filterByDateRange(DateTime start, DateTime end) async {
    state = const AsyncValue.loading();
    try {
      final transactions = await _repository.getTransactionsByDateRange(start, end);
      state = AsyncValue.data(transactions);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

/// Provider for TransactionNotifier
final transactionNotifierProvider =
    StateNotifierProvider<TransactionNotifier, AsyncValue<List<Transaction>>>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return TransactionNotifier(repository);
});

/// Provider for current month statistics
final currentMonthStatsProvider = FutureProvider<Map<String, double>>((ref) async {
  // Watch transactionNotifierProvider to refresh stats when transactions change
  ref.watch(transactionNotifierProvider);
  
  final repository = ref.watch(transactionRepositoryProvider);
  final now = DateTime.now();
  
  final income = await repository.getTotalIncomeByMonth(now.month, now.year);
  final expense = await repository.getTotalExpenseByMonth(now.month, now.year);
  
  return {
    'income': income,
    'expense': expense,
    'balance': income - expense,
  };
});

/// Provider for statistics by month/year (accepts date parameter)
final monthlyStatsProvider = FutureProvider.family<Map<String, double>, DateTime>((ref, date) async {
  ref.watch(transactionNotifierProvider);
  final repository = ref.watch(transactionRepositoryProvider);
  
  final income = await repository.getTotalIncomeByMonth(date.month, date.year);
  final expense = await repository.getTotalExpenseByMonth(date.month, date.year);
  
  return {
    'income': income,
    'expense': expense,
    'balance': income - expense,
  };
});
