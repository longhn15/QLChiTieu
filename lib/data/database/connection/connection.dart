// Mặc định ném lỗi nếu không khớp nền tảng nào (fallback)
import 'package:drift/drift.dart';

// Cú pháp đặc biệt của Dart:
// - Nếu có thư viện dart:io (Mobile/PC) -> Dùng file native.dart
// - Nếu có thư viện dart:html (Web) -> Dùng file web.dart
import 'native.dart' if (dart.library.html) 'web.dart';

// Gọi hàm connectToDatabase (nó sẽ tự trỏ đến hàm trong web.dart hoặc native.dart)
QueryExecutor connect(String name) => connectToDatabase(name);