import 'package:drift/drift.dart';
import 'package:expensetracker/domain/entities/transaction_type.dart';
import 'package:uuid/uuid.dart';
import 'tables.dart';

// Thay import cũ bằng file connection.dart mới tạo
import 'connection/connection.dart'; 

part 'database.g.dart';

@DriftDatabase(tables: [Categories, Budgets, TransactionEntries])
class AppDatabase extends _$AppDatabase {
  // SỬA: Gọi hàm connect() từ file connection.dart
  AppDatabase() : super(connect('money_manager_db'));

  @override
  int get schemaVersion => 1;
}