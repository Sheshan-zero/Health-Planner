class HealthGoals {
  final int? dailyCaloriesTarget;
  final int? dailyProteinTarget;
  final int? dailyCarbTarget;
  final int? dailyFatTarget;

  final double? dailyWaterTargetLiters;
  final int? dailyStepGoal;
  final int? weeklyWorkoutSessions;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  HealthGoals({
    this.dailyCaloriesTarget,
    this.dailyProteinTarget,
    this.dailyCarbTarget,
    this.dailyFatTarget,
    this.dailyWaterTargetLiters,
    this.dailyStepGoal,
    this.weeklyWorkoutSessions,
    this.createdAt,
    this.updatedAt,
  });

  HealthGoals copyWith({
    int? dailyCaloriesTarget,
    int? dailyProteinTarget,
    int? dailyCarbTarget,
    int? dailyFatTarget,
    double? dailyWaterTargetLiters,
    int? dailyStepGoal,
    int? weeklyWorkoutSessions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HealthGoals(
      dailyCaloriesTarget:
          dailyCaloriesTarget ?? this.dailyCaloriesTarget,
      dailyProteinTarget:
          dailyProteinTarget ?? this.dailyProteinTarget,
      dailyCarbTarget: dailyCarbTarget ?? this.dailyCarbTarget,
      dailyFatTarget: dailyFatTarget ?? this.dailyFatTarget,
      dailyWaterTargetLiters:
          dailyWaterTargetLiters ?? this.dailyWaterTargetLiters,
      dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
      weeklyWorkoutSessions:
          weeklyWorkoutSessions ?? this.weeklyWorkoutSessions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory HealthGoals.fromMap(Map<String, dynamic> map) {
    DateTime? _toDate(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is int) {
        // if stored as milliseconds
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return null;
    }

    double? _toDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    int? _toInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    return HealthGoals(
      dailyCaloriesTarget: _toInt(map['dailyCaloriesTarget']),
      dailyProteinTarget: _toInt(map['dailyProteinTarget']),
      dailyCarbTarget: _toInt(map['dailyCarbTarget']),
      dailyFatTarget: _toInt(map['dailyFatTarget']),
      dailyWaterTargetLiters:
          _toDouble(map['dailyWaterTargetLiters']),
      dailyStepGoal: _toInt(map['dailyStepGoal']),
      weeklyWorkoutSessions: _toInt(map['weeklyWorkoutSessions']),
      createdAt: _toDate(map['createdAt']),
      updatedAt: _toDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dailyCaloriesTarget': dailyCaloriesTarget,
      'dailyProteinTarget': dailyProteinTarget,
      'dailyCarbTarget': dailyCarbTarget,
      'dailyFatTarget': dailyFatTarget,
      'dailyWaterTargetLiters': dailyWaterTargetLiters,
      'dailyStepGoal': dailyStepGoal,
      'weeklyWorkoutSessions': weeklyWorkoutSessions,
      // createdAt/updatedAt are set in the service using server timestamps
    }..removeWhere((key, value) => value == null);
  }
}
