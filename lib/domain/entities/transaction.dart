import 'package:equatable/equatable.dart';
import 'transaction_type.dart';

/// Transaction entity representing income or expense
class Transaction extends Equatable {
  /// Unique identifier
  final String id;
  
  /// Transaction amount
  final double amount;
  
  /// Category ID
  final String categoryId;
  
  /// Transaction description/note
  final String? note;
  
  /// Transaction date and time
  final DateTime date;
  
  /// Transaction type (income/expense)
  final TransactionType type;

  const Transaction({
    required this.id,
    required this.amount,
    required this.categoryId,
    this.note,
    required this.date,
    required this.type,
  });

  /// Create a copy with updated fields
  Transaction copyWith({
    String? id,
    double? amount,
    String? categoryId,
    String? note,
    DateTime? date,
    TransactionType? type,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      date: date ?? this.date,
      type: type ?? this.type,
    );
  }

  @override
  List<Object?> get props => [id, amount, categoryId, note, date, type];
}
