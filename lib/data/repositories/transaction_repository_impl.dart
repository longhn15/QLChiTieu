import 'package:drift/drift.dart' as drift;
import '../../domain/entities/transaction.dart' as domain;
import '../../domain/entities/transaction_type.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../database/database.dart';
import '../mapper/mappers.dart';

/// Implementation of TransactionRepository using Drift
class TransactionRepositoryImpl implements TransactionRepository {
  final AppDatabase _db;

  TransactionRepositoryImpl(this._db);

  // ---------------------------------------------------------------------------
  // CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  @override
  Future<List<domain.Transaction>> getAllTransactions() async {
    // Select * from transaction_entries
    final query = _db.select(_db.transactionEntries);
    
    // Sắp xếp theo ngày giảm dần (mới nhất lên đầu)
    query.orderBy([(t) => drift.OrderingTerm.desc(t.date)]);

    final result = await query.get();
    return result.map((data) => data.toEntity()).toList();
  }

  @override
  Future<List<domain.Transaction>> getTransactionsByDateRange(
      DateTime start, DateTime end) async {
    final query = _db.select(_db.transactionEntries)
      ..where((t) => t.date.isBetweenValues(start, end))
      ..orderBy([(t) => drift.OrderingTerm.desc(t.date)]);

    final result = await query.get();
    return result.map((data) => data.toEntity()).toList();
  }

  @override
  Future<List<domain.Transaction>> getTransactionsByCategory(
      String categoryId) async {
    final query = _db.select(_db.transactionEntries)
      ..where((t) => t.categoryId.equals(categoryId))
      ..orderBy([(t) => drift.OrderingTerm.desc(t.date)]);

    final result = await query.get();
    return result.map((data) => data.toEntity()).toList();
  }

  @override
  Future<domain.Transaction> getTransactionById(String id) async {
    final query = _db.select(_db.transactionEntries)
      ..where((t) => t.id.equals(id));

    final result = await query.getSingle();
    return result.toEntity();
  }

  @override
  Future<void> createTransaction(domain.Transaction transaction) async {
    await _db.into(_db.transactionEntries).insert(transaction.toCompanion());
  }

  @override
  Future<void> updateTransaction(domain.Transaction transaction) async {
    // Sử dụng replace để update toàn bộ row dựa trên ID
    // Cần convert sang Data Class thay vì Companion cho hàm replace
    final data = TransactionTableData(
      id: transaction.id,
      amount: transaction.amount,
      categoryId: transaction.categoryId,
      note: transaction.note,
      date: transaction.date,
      type: transaction.type,
    );
    
    await _db.update(_db.transactionEntries).replace(data);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await (_db.delete(_db.transactionEntries)
      ..where((t) => t.id.equals(id)))
      .go();
  }

  // ---------------------------------------------------------------------------
  // STATISTICAL OPERATIONS (TÍNH TOÁN)
  // ---------------------------------------------------------------------------

  @override
  Future<double> getTotalIncomeByMonth(int month, int year) async {
    return _calculateTotalByTypeAndDate(TransactionType.income, month, year);
  }

  @override
  Future<double> getTotalExpenseByMonth(int month, int year) async {
    return _calculateTotalByTypeAndDate(TransactionType.expense, month, year);
  }

  @override
  Future<double> getExpenseByCategoryAndMonth(
      String categoryId, int month, int year) async {
    final start = DateTime(year, month, 1);
    // Ngày cuối cùng của tháng: ngày 0 của tháng sau
    final end = DateTime(year, month + 1, 0, 23, 59, 59);

    final amountCol = _db.transactionEntries.amount.sum();
    
    final query = _db.selectOnly(_db.transactionEntries)
      ..addColumns([amountCol])
      ..where(_db.transactionEntries.categoryId.equals(categoryId))
      ..where(_db.transactionEntries.type.equals(TransactionType.expense.index)) // Filter theo enum
      ..where(_db.transactionEntries.date.isBetweenValues(start, end));

    final result = await query.getSingle();
    return result.read(amountCol) ?? 0.0;
  }

  // Helper function để tính tổng tiền theo Type và Tháng
  Future<double> _calculateTotalByTypeAndDate(
      TransactionType type, int month, int year) async {
    
    // Tạo range ngày đầu tháng đến cuối tháng
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);

    // Định nghĩa cột tổng
    final amountCol = _db.transactionEntries.amount.sum();

    // Query tối ưu bằng SQL (Select SUM(amount) ...)
    final query = _db.selectOnly(_db.transactionEntries)
      ..addColumns([amountCol])
      ..where(_db.transactionEntries.type.equals(type.index)) // So sánh Enum index
      ..where(_db.transactionEntries.date.isBetweenValues(start, end));

    final result = await query.getSingle();
    
    // Trả về 0.0 nếu kết quả null
    return result.read(amountCol) ?? 0.0;
  }

  @override
  Future<bool> isCategoryInUse(String categoryId) async {
    final query = _db.select(_db.transactionEntries)
      ..where((t) => t.categoryId.equals(categoryId))
      ..limit(1);

    final result = await query.get();
    return result.isNotEmpty;
  }
}