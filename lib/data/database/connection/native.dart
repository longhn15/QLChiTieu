import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// Hàm kết nối dành cho MOBILE / DESKTOP
QueryExecutor connectToDatabase(String name) {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, '$name.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}