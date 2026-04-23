import 'package:flutter/foundation.dart';

class WeeklyStats {
  final DateTime weekStart; // Monday of the week
  final List<DateTime> dates;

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

  const WeeklyStats({
    required this.weekStart,
    required this.dates,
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

  factory WeeklyStats.empty(DateTime weekStart, List<DateTime> dates) {
    final zeros = List<int>.filled(dates.length, 0);
    return WeeklyStats(
      weekStart: weekStart,
      dates: dates,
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

  WeeklyStats copyWith({
    DateTime? weekStart,
    List<DateTime>? dates,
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
    return WeeklyStats(
      weekStart: weekStart ?? this.weekStart,
      dates: dates ?? this.dates,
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
      'weekStart': weekStart.toIso8601String(),
      'dates': dates.map((d) => d.toIso8601String()).toList(),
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

  factory WeeklyStats.fromMap(Map<String, dynamic> map) {
    return WeeklyStats(
      weekStart: DateTime.parse(map['weekStart'] as String),
      dates: (map['dates'] as List<dynamic>)
          .map((e) => DateTime.parse(e as String))
          .toList(),
      dailyCalories:
          (map['dailyCalories'] as List<dynamic>).cast<int>(),
      dailyWaterMl:
          (map['dailyWaterMl'] as List<dynamic>).cast<int>(),
      dailySteps: (map['dailySteps'] as List<dynamic>).cast<int>(),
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
