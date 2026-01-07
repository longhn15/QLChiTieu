import 'package:equatable/equatable.dart';

/// Budget entity for tracking spending limits per category
class Budget extends Equatable {
  /// Unique identifier
  final String id;
  
  /// Category ID this budget applies to
  final String categoryId;
  
  /// Budget amount limit
  final double amount;
  
  /// Month (1-12)
  final int month;
  
  /// Year
  final int year;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.month,
    required this.year,
  });

  /// Create a copy with updated fields
  Budget copyWith({
    String? id,
    String? categoryId,
    double? amount,
    int? month,
    int? year,
  }) {
    return Budget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }

  @override
  List<Object?> get props => [id, categoryId, amount, month, year];
}
