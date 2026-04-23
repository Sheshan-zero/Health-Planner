import 'package:cloud_firestore/cloud_firestore.dart';

enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
}

class MealEntry {
  final String? id;
  final MealType mealType;
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final DateTime? createdAt;

  MealEntry({
    this.id,
    required this.mealType,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.createdAt,
  });

  MealEntry copyWith({
    String? id,
    MealType? mealType,
    String? name,
    int? calories,
    int? protein,
    int? carbs,
    int? fat,
    DateTime? createdAt,
  }) {
    return MealEntry(
      id: id ?? this.id,
      mealType: mealType ?? this.mealType,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static MealType _mealTypeFromString(String? value) {
    switch (value) {
      case 'breakfast':
        return MealType.breakfast;
      case 'lunch':
        return MealType.lunch;
      case 'dinner':
        return MealType.dinner;
      case 'snack':
      default:
        return MealType.snack;
    }
  }

  static String _mealTypeToString(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return 'breakfast';
      case MealType.lunch:
        return 'lunch';
      case MealType.dinner:
        return 'dinner';
      case MealType.snack:
        return 'snack';
    }
  }

  factory MealEntry.fromMap(Map<String, dynamic> map) {
    DateTime? _toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return MealEntry(
      id: map['id'] as String?,
      mealType: _mealTypeFromString(map['mealType'] as String?),
      name: (map['name'] as String?) ?? '',
      calories: _toInt(map['calories']),
      protein: _toInt(map['protein']),
      carbs: _toInt(map['carbs']),
      fat: _toInt(map['fat']),
      createdAt: _toDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mealType': _mealTypeToString(mealType),
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : null,
    }..removeWhere((key, value) => value == null);
  }
}
