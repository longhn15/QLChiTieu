import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

/// Hàm kết nối dành cho WEB
QueryExecutor connectToDatabase(String name) {
  return LazyDatabase(() async {
    // Load sqlite3.wasm thủ công
    final sqlite3 = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
    
    // Tạo file system ảo
    final fileSystem = await IndexedDbFileSystem.open(dbName: 'my_app_storage');
    sqlite3.registerVirtualFileSystem(fileSystem, makeDefault: true);

    return WasmDatabase(
      sqlite3: sqlite3,
      path: '/drift_db/$name.db',
    );
  });
}