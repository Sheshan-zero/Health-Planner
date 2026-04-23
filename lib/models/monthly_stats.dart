import 'package:flutter/foundation.dart';

class MonthlyStats {
  final DateTime monthStart; // e.g. 2025-01-01
  final int daysInMonth;

  final List<int> dailyCalories;
  final List<int> dailyWaterMl;
  final List<int> dailySteps;
  final List<int> dailyWorkouts;

  final int totalCalories;
  final double averageCalories;
  final int totalWaterMl;
  final double averageWaterMl;
  final int totalSteps;
  final double averageSteps;
  final int totalWorkouts;
  final double averageWorkouts;

  const MonthlyStats({
    required this.monthStart,
    required this.daysInMonth,
    required this.dailyCalories,
    required this.dailyWaterMl,
    required this.dailySteps,
    required this.dailyWorkouts,
    required this.totalCalories,
    required this.averageCalories,
    required this.totalWaterMl,
    required this.averageWaterMl,
    required this.totalSteps,
    required this.averageSteps,
    required this.totalWorkouts,
    required this.averageWorkouts,
  });

  factory MonthlyStats.empty(DateTime monthStart, int daysInMonth) {
    final zeros = List<int>.filled(daysInMonth, 0);
    return MonthlyStats(
      monthStart: monthStart,
      daysInMonth: daysInMonth,
      dailyCalories: zeros,
      dailyWaterMl: zeros,
      dailySteps: zeros,
      dailyWorkouts: zeros,
      totalCalories: 0,
      averageCalories: 0,
      totalWaterMl: 0,
      averageWaterMl: 0,
      totalSteps: 0,
      averageSteps: 0,
      totalWorkouts: 0,
      averageWorkouts: 0,
    );
  }

  MonthlyStats copyWith({
    DateTime? monthStart,
    int? daysInMonth,
    List<int>? dailyCalories,
    List<int>? dailyWaterMl,
    List<int>? dailySteps,
    List<int>? dailyWorkouts,
    int? totalCalories,
    double? averageCalories,
    int? totalWaterMl,
    double? averageWaterMl,
    int? totalSteps,
    double? averageSteps,
    int? totalWorkouts,
    double? averageWorkouts,
  }) {
    return MonthlyStats(
      monthStart: monthStart ?? this.monthStart,
      daysInMonth: daysInMonth ?? this.daysInMonth,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      dailyWaterMl: dailyWaterMl ?? this.dailyWaterMl,
      dailySteps: dailySteps ?? this.dailySteps,
      dailyWorkouts: dailyWorkouts ?? this.dailyWorkouts,
      totalCalories: totalCalories ?? this.totalCalories,
      averageCalories: averageCalories ?? this.averageCalories,
      totalWaterMl: totalWaterMl ?? this.totalWaterMl,
      averageWaterMl: averageWaterMl ?? this.averageWaterMl,
      totalSteps: totalSteps ?? this.totalSteps,
      averageSteps: averageSteps ?? this.averageSteps,
      totalWorkouts: totalWorkouts ?? this.totalWorkouts,
      averageWorkouts: averageWorkouts ?? this.averageWorkouts,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'monthStart': monthStart.toIso8601String(),
      'daysInMonth': daysInMonth,
      'dailyCalories': dailyCalories,
      'dailyWaterMl': dailyWaterMl,
      'dailySteps': dailySteps,
      'dailyWorkouts': dailyWorkouts,
      'totalCalories': totalCalories,
      'averageCalories': averageCalories,
      'totalWaterMl': totalWaterMl,
      'averageWaterMl': averageWaterMl,
      'totalSteps': totalSteps,
      'averageSteps': averageSteps,
      'totalWorkouts': totalWorkouts,
      'averageWorkouts': averageWorkouts,
    };
  }

  factory MonthlyStats.fromMap(Map<String, dynamic> map) {
    return MonthlyStats(
      monthStart: DateTime.parse(map['monthStart'] as String),
      daysInMonth: map['daysInMonth'] as int,
      dailyCalories:
          (map['dailyCalories'] as List<dynamic>).cast<int>(),
      dailyWaterMl:
          (map['dailyWaterMl'] as List<dynamic>).cast<int>(),
      dailySteps:
          (map['dailySteps'] as List<dynamic>).cast<int>(),
      dailyWorkouts:
          (map['dailyWorkouts'] as List<dynamic>).cast<int>(),
      totalCalories: map['totalCalories'] as int,
      averageCalories: (map['averageCalories'] as num).toDouble(),
      totalWaterMl: map['totalWaterMl'] as int,
      averageWaterMl: (map['averageWaterMl'] as num).toDouble(),
      totalSteps: map['totalSteps'] as int,
      averageSteps: (map['averageSteps'] as num).toDouble(),
      totalWorkouts: map['totalWorkouts'] as int,
      averageWorkouts: (map['averageWorkouts'] as num).toDouble(),
    );
  }
}
