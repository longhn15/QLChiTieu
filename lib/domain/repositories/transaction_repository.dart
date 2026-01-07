import '../entities/transaction.dart';

/// Repository interface for Transaction operations
abstract class TransactionRepository {
  Future<List<Transaction>> getAllTransactions();
  Future<List<Transaction>> getTransactionsByDateRange(DateTime start, DateTime end);
  Future<List<Transaction>> getTransactionsByCategory(String categoryId);
  Future<Transaction> getTransactionById(String id);
  Future<void> createTransaction(Transaction transaction);
  Future<void> updateTransaction(Transaction transaction);
  Future<void> deleteTransaction(String id);
  Future<double> getTotalIncomeByMonth(int month, int year);
  Future<double> getTotalExpenseByMonth(int month, int year);
  Future<double> getExpenseByCategoryAndMonth(String categoryId, int month, int year);
  
  /// Check if a category is being used in any transactions
  Future<bool> isCategoryInUse(String categoryId);
}
