import 'package:drift/drift.dart' as drift;
import '../../domain/entities/budget.dart' as domain;
import '../../domain/repositories/budget_repository.dart';
import '../database/database.dart';
import '../mapper/mappers.dart';

/// Implementation of BudgetRepository using Drift
class BudgetRepositoryImpl implements BudgetRepository {
  final AppDatabase _db;

  BudgetRepositoryImpl(this._db);

  // ---------------------------------------------------------------------------
  // CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  @override
  Future<List<domain.Budget>> getAllBudgets() async {
    final query = _db.select(_db.budgets);
    
    // Sắp xếp theo năm và tháng giảm dần (gần nhất lên đầu)
    query.orderBy([
      (b) => drift.OrderingTerm.desc(b.year),
      (b) => drift.OrderingTerm.desc(b.month),
    ]);

    final result = await query.get();
    return result.map((data) => data.toEntity()).toList();
  }

  @override
  Future<domain.Budget?> getBudgetByCategoryAndMonth(
      String categoryId, int month, int year) async {
    final query = _db.select(_db.budgets)
      ..where((b) => b.categoryId.equals(categoryId) & 
                     b.month.equals(month) & 
                     b.year.equals(year));

    // getSingleOrNull trả về null nếu không tìm thấy, thay vì ném lỗi
    final result = await query.getSingleOrNull();
    
    return result?.toEntity();
  }

  @override
  Future<List<domain.Budget>> getBudgetsByMonth(int month, int year) async {
    final query = _db.select(_db.budgets)
      ..where((b) => b.month.equals(month) & b.year.equals(year));

    final result = await query.get();
    return result.map((data) => data.toEntity()).toList();
  }

  @override
  Future<void> createBudget(domain.Budget budget) async {
    await _db.into(_db.budgets).insert(budget.toCompanion());
  }

  @override
  Future<void> updateBudget(domain.Budget budget) async {
    // Tạo object Data Class để replace
    final data = BudgetTableData(
      id: budget.id,
      categoryId: budget.categoryId,
      amount: budget.amount,
      month: budget.month,
      year: budget.year,
    );

    // Thay thế toàn bộ dòng có ID tương ứng
    await _db.update(_db.budgets).replace(data);
  }

  @override
  Future<void> deleteBudget(String id) async {
    await (_db.delete(_db.budgets)
      ..where((b) => b.id.equals(id)))
      .go();
  }
}