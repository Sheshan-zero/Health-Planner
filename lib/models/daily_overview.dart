class DailyOverview {
  final String uid;
  final String dateId; // "yyyy-MM-dd"

  final int totalCalories;
  final int totalProtein;
  final int totalCarbs;
  final int totalFat;

  final int totalWaterMl;
  final int totalSteps;
  final int workoutsCount;
  final int mealsCount;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  DailyOverview({
    required this.uid,
    required this.dateId,
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalCarbs = 0,
    this.totalFat = 0,
    this.totalWaterMl = 0,
    this.totalSteps = 0,
    this.workoutsCount = 0,
    this.mealsCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  DailyOverview copyWith({
    String? uid,
    String? dateId,
    int? totalCalories,
    int? totalProtein,
    int? totalCarbs,
    int? totalFat,
    int? totalWaterMl,
    int? totalSteps,
    int? workoutsCount,
    int? mealsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyOverview(
      uid: uid ?? this.uid,
      dateId: dateId ?? this.dateId,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProtein: totalProtein ?? this.totalProtein,
      totalCarbs: totalCarbs ?? this.totalCarbs,
      totalFat: totalFat ?? this.totalFat,
      totalWaterMl: totalWaterMl ?? this.totalWaterMl,
      totalSteps: totalSteps ?? this.totalSteps,
      workoutsCount: workoutsCount ?? this.workoutsCount,
      mealsCount: mealsCount ?? this.mealsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory DailyOverview.fromMap({
    required String uid,
    required String dateId,
    required Map<String, dynamic> map,
  }) {
    DateTime? _toDate(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is int) {
        // milliseconds since epoch
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return null;
    }

    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return DailyOverview(
      uid: uid,
      dateId: dateId,
      totalCalories: _toInt(map['totalCalories']),
      totalProtein: _toInt(map['totalProtein']),
      totalCarbs: _toInt(map['totalCarbs']),
      totalFat: _toInt(map['totalFat']),
      totalWaterMl: _toInt(map['totalWaterMl']),
      totalSteps: _toInt(map['totalSteps']),
      workoutsCount: _toInt(map['workoutsCount']),
      mealsCount: _toInt(map['mealsCount']),
      createdAt: _toDate(map['createdAt']),
      updatedAt: _toDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbs': totalCarbs,
      'totalFat': totalFat,
      'totalWaterMl': totalWaterMl,
      'totalSteps': totalSteps,
      'workoutsCount': workoutsCount,
      'mealsCount': mealsCount,
      // createdAt / updatedAt set in service, usually with server timestamps
    };
  }
}
