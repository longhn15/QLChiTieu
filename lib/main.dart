
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'data/database/database.dart';
import 'data/database/default_categories.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Tạo database instance
  final database = AppDatabase();

  // 2. Khởi tạo dữ liệu mặc định
  await _initializeDefaultCategories(database);

  // 3. Chạy App
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
      ],
      child: const MyApp(),
    ),
  );
}

Future<void> _initializeDefaultCategories(AppDatabase db) async {
  try {
    debugPrint('🔧 Initializing default categories...');
    
    // Select categories hiện có
    final existingCategories = await db.select(db.categories).get();
    debugPrint('📊 Found ${existingCategories.length} existing categories');

    if (existingCategories.isEmpty) {
      debugPrint('➕ Adding default categories...');

      // Lấy categories từ DefaultCategories
      final expenseCategories = DefaultCategories.getDefaultExpenseCategories();
      final incomeCategories = DefaultCategories.getDefaultIncomeCategories();

      await db.batch((batch) {
        // Insert Chi tiêu
        for (var cat in expenseCategories) {
          batch.insert(db.categories, cat);
        }

        // Insert Thu nhập
        for (var cat in incomeCategories) {
          batch.insert(db.categories, cat);
        }
      });

      debugPrint('✨ Default categories initialized successfully!');
    } else {
      debugPrint('⏭️  Categories already exist, skipping initialization');
    }
  } catch (e) {
    debugPrint('❌ Error initializing categories: $e');
  }
}

// SỬA LỖI 3: Đảm bảo class MyApp nằm bên ngoài và đóng ngoặc đầy đủ
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}