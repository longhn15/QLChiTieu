import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Category entity for grouping transactions
class Category extends Equatable {
  /// Unique identifier
  final String id;
  
  /// Category name
  final String name;
  
  /// Icon code point
  final int iconCodePoint;
  
  /// Icon color value
  final int colorValue;
  
  /// Whether this is an income or expense category
  final bool isIncome;

  const Category({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
    required this.isIncome,
  });

  /// Get Icon from code point
  @pragma('vm:prefer-inline')
  IconData getIcon() => IconData(iconCodePoint, fontFamily: 'MaterialIcons');
  
  /// Get Color from value
  Color getColor() => Color(colorValue);

  /// Create a copy with updated fields
  Category copyWith({
    String? id,
    String? name,
    int? iconCodePoint,
    int? colorValue,
    bool? isIncome,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      isIncome: isIncome ?? this.isIncome,
    );
  }

  @override
  List<Object?> get props => [id, name, iconCodePoint, colorValue, isIncome];
}
