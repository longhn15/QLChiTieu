import 'package:flutter/material.dart';
import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';
import '../database/database.dart';

/// Seed default categories for new users
class DefaultCategories {
  static const _uuid = Uuid();

  /// Get default expense categories
  static List<CategoriesCompanion> getDefaultExpenseCategories() {
    return [
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Ăn uống'),
        iconCodePoint: drift.Value(Icons.restaurant.codePoint),
        colorValue: drift.Value(Colors.orange.value),
        isIncome: const drift.Value(false),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Di chuyển'),
        iconCodePoint: drift.Value(Icons.directions_car.codePoint),
        colorValue: drift.Value(Colors.blue.value),
        isIncome: const drift.Value(false),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Mua sắm'),
        iconCodePoint: drift.Value(Icons.shopping_bag.codePoint),
        colorValue: drift.Value(Colors.purple.value),
        isIncome: const drift.Value(false),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Giải trí'),
        iconCodePoint: drift.Value(Icons.movie.codePoint),
        colorValue: drift.Value(Colors.pink.value),
        isIncome: const drift.Value(false),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Sức khỏe'),
        iconCodePoint: drift.Value(Icons.local_hospital.codePoint),
        colorValue: drift.Value(Colors.red.value),
        isIncome: const drift.Value(false),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Giáo dục'),
        iconCodePoint: drift.Value(Icons.school.codePoint),
        colorValue: drift.Value(Colors.indigo.value),
        isIncome: const drift.Value(false),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Nhà cửa'),
        iconCodePoint: drift.Value(Icons.home.codePoint),
        colorValue: drift.Value(Colors.brown.value),
        isIncome: const drift.Value(false),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Điện thoại'),
        iconCodePoint: drift.Value(Icons.phone_android.codePoint),
        colorValue: drift.Value(Colors.cyan.value),
        isIncome: const drift.Value(false),
      ),
    ];
  }

  /// Get default income categories
  static List<CategoriesCompanion> getDefaultIncomeCategories() {
    return [
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Lương'),
        iconCodePoint: drift.Value(Icons.attach_money.codePoint),
        colorValue: drift.Value(Colors.green.value),
        isIncome: const drift.Value(true),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Thưởng'),
        iconCodePoint: drift.Value(Icons.card_giftcard.codePoint),
        colorValue: drift.Value(Colors.amber.value),
        isIncome: const drift.Value(true),
      ),
      CategoriesCompanion(
        id: drift.Value(_uuid.v4()),
        name: const drift.Value('Đầu tư'),
        iconCodePoint: drift.Value(Icons.trending_up.codePoint),
        colorValue: drift.Value(Colors.teal.value),
        isIncome: const drift.Value(true),
      ),
    ];
  }

}
