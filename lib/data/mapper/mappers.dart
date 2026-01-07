import 'package:drift/drift.dart';
import 'package:expensetracker/data/database/database.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/budget.dart';

// -----------------------------------------------------------------------------
// MAPPER CHO CATEGORY
// -----------------------------------------------------------------------------
extension CategoryMapper on CategoryTableData {
  // Chuyển từ DB row -> Entity
  Category toEntity() {
    return Category(
      id: id,
      name: name,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
      isIncome: isIncome,
    );
  }
}

extension CategoryEntityMapper on Category {
  // Chuyển từ Entity -> DB Insert Object (Companion)
  CategoriesCompanion toCompanion() {
    return CategoriesCompanion.insert(
      id: Value(id), // Nếu id rỗng, Drift sẽ tự sinh UUID nhờ clientDefault
      name: name,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
      isIncome: isIncome,
    );
  }
}

// -----------------------------------------------------------------------------
// MAPPER CHO TRANSACTION
// -----------------------------------------------------------------------------
extension TransactionMapper on TransactionTableData {
  Transaction toEntity() {
    return Transaction(
      id: id,
      amount: amount,
      categoryId: categoryId,
      note: note,
      date: date,
      type: type, // Drift đã tự convert int -> Enum nhờ Converter
    );
  }
}

extension TransactionEntityMapper on Transaction {
  TransactionEntriesCompanion toCompanion() {
    return TransactionEntriesCompanion.insert(
      id: Value(id),
      amount: amount,
      categoryId: categoryId,
      note: Value(note), // Lưu ý: note có thể null nên dùng Value()
      date: date,
      type: type,
    );
  }
}

// -----------------------------------------------------------------------------
// MAPPER CHO BUDGET
// -----------------------------------------------------------------------------
extension BudgetMapper on BudgetTableData {
  Budget toEntity() {
    return Budget(
      id: id,
      categoryId: categoryId,
      amount: amount,
      month: month,
      year: year,
    );
  }
}

extension BudgetEntityMapper on Budget {
  BudgetsCompanion toCompanion() {
    return BudgetsCompanion.insert(
      id: Value(id),
      categoryId: categoryId,
      amount: amount,
      month: month,
      year: year,
    );
  }
}