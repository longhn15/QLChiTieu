import 'package:drift/drift.dart';
import 'package:expensetracker/domain/entities/transaction_type.dart';
import 'package:uuid/uuid.dart'; // Dùng để sinh ID tự động

// 1. Bộ chuyển đổi Enum <-> Số nguyên (Để lưu TransactionType vào DB)
class TransactionTypeConverter extends TypeConverter<TransactionType, int> {
  const TransactionTypeConverter();

  @override
  TransactionType fromSql(int fromDb) {
    return TransactionType.values[fromDb]; // 0 -> income, 1 -> expense
  }

  @override
  int toSql(TransactionType value) {
    return value.index;
  }
}

// ==========================================
// 2. Bảng Categories
// ==========================================
@DataClassName('CategoryTableData') // Đổi tên class sinh ra để tránh trùng với Entity của bạn
class Categories extends Table {
  // Entity dùng String id, nên ta dùng text().clientDefault để tự sinh UUID
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  
  TextColumn get name => text()();
  IntColumn get iconCodePoint => integer()();
  IntColumn get colorValue => integer()();
  BoolColumn get isIncome => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

// ==========================================
// 3. Bảng Budgets
// ==========================================
@DataClassName('BudgetTableData')
class Budgets extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  
  // Khóa ngoại trỏ đến bảng Categories
  TextColumn get categoryId => text().references(Categories, #id)();
  
  RealColumn get amount => real()();
  IntColumn get month => integer()();
  IntColumn get year => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// ==========================================
// 4. Bảng Transactions
// (Đặt tên TransactionEntries để tránh trùng từ khóa Transaction của hệ thống)
// ==========================================
@DataClassName('TransactionTableData')
class TransactionEntries extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  
  RealColumn get amount => real()();
  
  // Khóa ngoại trỏ đến bảng Categories
  TextColumn get categoryId => text().references(Categories, #id)();
  
  TextColumn get note => text().nullable()();
  DateTimeColumn get date => dateTime()();
  
  // Lưu Enum bằng Converter
  IntColumn get type => integer().map(const TransactionTypeConverter())();

  @override
  Set<Column> get primaryKey => {id};
}