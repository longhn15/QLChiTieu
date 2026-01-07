import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

// Singleton in-memory storage
final Map<String, List<Map<String, Object?>>> _globalTables = {};
// Track column names for each table
final Map<String, List<String>> _tableColumns = {};

/// Web database connection - using in-memory storage for demo
QueryExecutor connectToDatabase(String name) {
  // For web platform, we'll use a simple in-memory database
  // This is a limitation but works for demo purposes
  // In production, you would need to setup WASM properly or use a different storage solution
  
  debugPrint('🌐 [WEB] connectToDatabase called with name: $name');
  return _WebExecutor();
}

class _WebExecutor extends QueryExecutor implements TransactionExecutor {
  // Use global singleton storage instead of instance variable
  Map<String, List<Map<String, Object?>>> get _tables => _globalTables;
  
  _WebExecutor() {
    debugPrint('🌐 [WEB] _WebExecutor created');
    debugPrint('🌐 [WEB] Current tables: ${_globalTables.keys.toList()}');
  }
  
  @override
  SqlDialect get dialect => SqlDialect.sqlite;
  
  @override
  TransactionExecutor beginTransaction() => this;

  @override
  TransactionExecutor beginExclusive() => this;

  @override
  Future<bool> ensureOpen(QueryExecutorUser user) async {
    // For web, pass versionBefore = 1 (same as versionNow) to skip migration
    // This tells Drift the database is already at the current schema version
    // Web uses in-memory storage, so no migration needed
    await user.beforeOpen.call(this, OpeningDetails(1, 1));
    return true;
  }

  @override
  Future<void> runBatched(BatchedStatements statements) async {
    for (var i = 0; i < statements.statements.length; i++) {
      final sql = statements.statements[i];
      final args = i < statements.arguments.length 
          ? statements.arguments[i] as List<Object?>
          : <Object?>[];
      await runCustom(sql, args);
    }
  }

  @override
  Future<void> runCustom(String statement, [List<Object?>? args]) async {
    debugPrint('🟣 [WEB CUSTOM] SQL: $statement');
    debugPrint('🟣 [WEB CUSTOM] Args: $args');
    
    final upperStatement = statement.toUpperCase();
    
    // Parse CREATE TABLE to get column names
    if (upperStatement.contains('CREATE TABLE')) {
      final match = RegExp(r'CREATE TABLE (?:IF NOT EXISTS\s+)?(\w+)\s*\((.*?)\)', 
          caseSensitive: false, dotAll: true).firstMatch(statement);
      if (match != null) {
        final tableName = match.group(1)!;
        final columnDef = match.group(2)!;
        
        // Extract column names from CREATE TABLE
        final columnNames = <String>[];
        final colMatches = RegExp(r'(\w+)\s+\w+', caseSensitive: false).allMatches(columnDef);
        for (final colMatch in colMatches) {
          columnNames.add(colMatch.group(1)!);
        }
        
        _tables[tableName] = [];
        _tableColumns[tableName] = columnNames;
        debugPrint('🟣 [WEB CUSTOM] Created table: $tableName with columns: $columnNames');
      }
    }
    // Handle INSERT statements
    else if (upperStatement.contains('INSERT INTO')) {
      final match = RegExp(r'INSERT INTO (\w+)', caseSensitive: false)
          .firstMatch(statement);
      if (match != null) {
        final tableName = match.group(1)!;
        _tables.putIfAbsent(tableName, () => []);
        
        // Map arguments to column names
        final row = <String, Object?>{};
        final argsList = args ?? [];
        final columnNames = _tableColumns[tableName] ?? [];
        
        for (var i = 0; i < argsList.length && i < columnNames.length; i++) {
          row[columnNames[i]] = argsList[i];
        }
        // If we don't have column info, use generic col_X names
        if (columnNames.isEmpty) {
          for (var i = 0; i < argsList.length; i++) {
            row['col_$i'] = argsList[i];
          }
        }
        
        _tables[tableName]!.add(row);
        
        debugPrint('🟣 [WEB INSERT] Table: $tableName');
        debugPrint('🟣 [WEB INSERT] Row data: $row');
        debugPrint('🟣 [WEB INSERT] Total rows: ${_tables[tableName]!.length}');
      }
    }
  }

  @override
  Future<int> runDelete(String statement, List<Object?> args) async {
    // Simple delete implementation
    return 0;
  }

  @override
  Future<int> runInsert(String statement, List<Object?> args) async {
    // Simple insert implementation
    final match = RegExp(r'INSERT INTO (\w+)', caseSensitive: false)
        .firstMatch(statement);
    if (match != null) {
      final tableName = match.group(1)!;
      if (!_tables.containsKey(tableName)) {
        _tables[tableName] = [];
      }
      
      // Create a simple row with the args
      final row = <String, Object?>{};
      for (var i = 0; i < args.length; i++) {
        row['col_$i'] = args[i];
      }
      _tables[tableName]!.add(row);
      
      debugPrint('🔵 [WEB INSERT] Table: $tableName, Row: $row');
      debugPrint('🔵 [WEB INSERT] Total rows: ${_tables[tableName]!.length}');
      
      return 1;
    }
    return 0;
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
      String statement, List<Object?> args) async {
    // Simple select implementation
    final match = RegExp(r'FROM (\w+)', caseSensitive: false)
        .firstMatch(statement);
    if (match != null) {
      final tableName = match.group(1)!;
      final result = _tables[tableName] ?? [];
      
      debugPrint('🟢 [WEB SELECT] Table: $tableName');
      debugPrint('🟢 [WEB SELECT] Rows in storage: ${_tables[tableName]?.length ?? 0}');
      debugPrint('🟢 [WEB SELECT] Returning: ${result.length} rows');
      if (result.isNotEmpty) {
        debugPrint('🟢 [WEB SELECT] First row: ${result.first}');
      }
      
      return result;
    }
    return [];
  }

  @override
  Future<int> runUpdate(String statement, List<Object?> args) async {
    // Simple update implementation
    return 0;
  }

  @override
  Future<void> rollback() async {
    // No-op for in-memory database
  }

  @override
  Future<void> send() async {
    // No-op for transaction executor
  }

  @override
  bool get supportsNestedTransactions => false;
}
