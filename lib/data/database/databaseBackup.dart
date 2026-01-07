// import 'package:drift/drift.dart';

// // Conditional imports for platform-specific database connections
// import 'connection/connection.dart'
//     if (dart.library.io) 'connection/native.dart'
//     if (dart.library.html) 'connection/web.dart';

// part 'database.g.dart';

// /// Categories table definition
// class Categories extends Table {
//   TextColumn get id => text()();
//   TextColumn get name => text().withLength(min: 1, max: 50)();
//   IntColumn get iconCodePoint => integer()();
//   IntColumn get colorValue => integer()();
//   BoolColumn get isIncome => boolean()();

//   @override
//   Set<Column> get primaryKey => {id};
// }

// /// Transactions table definition
// class Transactions extends Table {
//   TextColumn get id => text()();
//   RealColumn get amount => real().check(amount.isBiggerThanValue(0))();
//   TextColumn get categoryId => text().references(Categories, #id)();
//   TextColumn get note => text().nullable()();
//   DateTimeColumn get date => dateTime()();
//   TextColumn get type => text()(); // 'income' or 'expense'

//   @override
//   Set<Column> get primaryKey => {id};
// }

// /// Budgets table definition
// class Budgets extends Table {
//   TextColumn get id => text()();
//   TextColumn get categoryId => text().references(Categories, #id)();
//   RealColumn get amount => real().check(amount.isBiggerThanValue(0))();
//   IntColumn get month => integer().check(month.isBetweenValues(1, 12))();
//   IntColumn get year => integer()();

//   @override
//   Set<Column> get primaryKey => {id};
// }

// /// Main database class
// @DriftDatabase(tables: [Categories, Transactions, Budgets])
// class AppDatabase extends _$AppDatabase {
//   AppDatabase() : super(connectToDatabase('expense_tracker'));

//   @override
//   int get schemaVersion => 1;

//   @override
//   MigrationStrategy get migration => MigrationStrategy(
//     onCreate: (Migrator m) async {
//       // Create all tables when database is first created
//       await m.createAll();
//     },
//     onUpgrade: (Migrator m, int from, int to) async {
//       // Future schema upgrades will be handled here
//       // For example: if (from == 1 && to == 2) { /* migration code */ }
//     },
//   );

//   // Category DAOs
//   Future<List<Category>> getAllCategories() => select(categories).get();
  
//   Future<List<Category>> getCategoriesByType(bool isIncome) =>
//       (select(categories)..where((t) => t.isIncome.equals(isIncome))).get();
  
//   Future<Category> getCategoryById(String id) =>
//       (select(categories)..where((t) => t.id.equals(id))).getSingle();
  
//   Future<int> insertCategory(CategoriesCompanion entry) =>
//       into(categories).insert(entry);
  
//   Future<bool> updateCategory(Category entry) =>
//       update(categories).replace(entry);
  
//   Future<int> deleteCategory(String id) =>
//       (delete(categories)..where((t) => t.id.equals(id))).go();

//   // Transaction DAOs
//   Future<List<Transaction>> getAllTransactions() =>
//       (select(transactions)..orderBy([(t) => OrderingTerm.desc(t.date)])).get();
  
//   Future<List<Transaction>> getTransactionsByDateRange(
//       DateTime startDate, DateTime endDate) =>
//       (select(transactions)
//             ..where((t) =>
//                 t.date.isBiggerOrEqualValue(startDate) &
//                 t.date.isSmallerOrEqualValue(endDate))
//             ..orderBy([(t) => OrderingTerm.desc(t.date)]))
//           .get();
  
//   Future<List<Transaction>> getTransactionsByCategory(String categoryId) =>
//       (select(transactions)
//             ..where((t) => t.categoryId.equals(categoryId))
//             ..orderBy([(t) => OrderingTerm.desc(t.date)]))
//           .get();
  
//   Future<Transaction> getTransactionById(String id) =>
//       (select(transactions)..where((t) => t.id.equals(id))).getSingle();
  
//   Future<int> insertTransaction(TransactionsCompanion entry) =>
//       into(transactions).insert(entry);
  
//   Future<bool> updateTransaction(Transaction entry) =>
//       update(transactions).replace(entry);
  
//   Future<int> deleteTransaction(String id) =>
//       (delete(transactions)..where((t) => t.id.equals(id))).go();

//   // Budget DAOs
//   Future<List<Budget>> getAllBudgets() => select(budgets).get();
  
//   Future<Budget?> getBudgetByCategoryAndMonth(
//       String categoryId, int month, int year) =>
//       (select(budgets)
//             ..where((t) =>
//                 t.categoryId.equals(categoryId) &
//                 t.month.equals(month) &
//                 t.year.equals(year)))
//           .getSingleOrNull();
  
//   Future<List<Budget>> getBudgetsByMonth(int month, int year) =>
//       (select(budgets)
//             ..where((t) => t.month.equals(month) & t.year.equals(year)))
//           .get();
  
//   Future<int> insertBudget(BudgetsCompanion entry) =>
//       into(budgets).insert(entry);
  
//   Future<bool> updateBudget(Budget entry) =>
//       update(budgets).replace(entry);
  
//   Future<int> deleteBudget(String id) =>
//       (delete(budgets)..where((t) => t.id.equals(id))).go();

//   // Statistics queries
//   Future<double> getTotalIncomeByMonth(int month, int year) async {
//     final startDate = DateTime(year, month, 1);
//     final endDate = DateTime(year, month + 1, 0, 23, 59, 59);
    
//     final query = selectOnly(transactions)
//       ..addColumns([transactions.amount.sum()])
//       ..where(transactions.type.equals('income') &
//           transactions.date.isBiggerOrEqualValue(startDate) &
//           transactions.date.isSmallerOrEqualValue(endDate));
    
//     final result = await query.getSingleOrNull();
//     return result?.read(transactions.amount.sum()) ?? 0.0;
//   }

//   Future<double> getTotalExpenseByMonth(int month, int year) async {
//     final startDate = DateTime(year, month, 1);
//     final endDate = DateTime(year, month + 1, 0, 23, 59, 59);
    
//     final query = selectOnly(transactions)
//       ..addColumns([transactions.amount.sum()])
//       ..where(transactions.type.equals('expense') &
//           transactions.date.isBiggerOrEqualValue(startDate) &
//           transactions.date.isSmallerOrEqualValue(endDate));
    
//     final result = await query.getSingleOrNull();
//     return result?.read(transactions.amount.sum()) ?? 0.0;
//   }

//   Future<double> getExpenseByCategoryAndMonth(
//       String categoryId, int month, int year) async {
//     final startDate = DateTime(year, month, 1);
//     final endDate = DateTime(year, month + 1, 0, 23, 59, 59);
    
//     final query = selectOnly(transactions)
//       ..addColumns([transactions.amount.sum()])
//       ..where(transactions.categoryId.equals(categoryId) &
//           transactions.type.equals('expense') &
//           transactions.date.isBiggerOrEqualValue(startDate) &
//           transactions.date.isSmallerOrEqualValue(endDate));
    
//     final result = await query.getSingleOrNull();
//     return result?.read(transactions.amount.sum()) ?? 0.0;
//   }
// }
