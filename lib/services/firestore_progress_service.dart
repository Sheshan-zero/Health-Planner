import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:health_planner/models/weekly_stats.dart';
import 'package:health_planner/models/monthly_stats.dart';
import 'package:health_planner/models/achievement.dart';

class FirestoreProgressService {
  FirestoreProgressService._internal();

  static final FirestoreProgressService _instance =
      FirestoreProgressService._internal();

  factory FirestoreProgressService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _daysCollection(
      String uid) {
    return _db
        .collection('dailyData')
        .doc(uid)
        .collection('days');
  }

  String _dateId(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  // ---------- Date helpers ----------

  /// Monday as start of week
  DateTime getWeekStart(DateTime date) {
    final weekday = date.weekday; // 1 = Monday ... 7 = Sunday
    return DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: weekday - 1));
  }

  List<DateTime> getWeekDates(DateTime dateInWeek) {
    final start = getWeekStart(dateInWeek);
    return List.generate(
      7,
      (index) => start.add(Duration(days: index)),
    );
  }

  DateTime getMonthStart(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  int getDaysInMonth(DateTime monthStart) {
    final nextMonth = DateTime(
      monthStart.year,
      monthStart.month + 1,
      1,
    );
    return nextMonth
        .subtract(const Duration(days: 1))
        .day;
  }

  // ---------- Weekly aggregation ----------

  Future<WeeklyStats> getWeeklyStats(
    String uid,
    DateTime dateInWeek,
  ) async {
    final weekStart = getWeekStart(dateInWeek);
    final dates = getWeekDates(dateInWeek);
    final docsSnapshot = await _daysCollection(uid).get();

    final docsById = {
      for (final doc in docsSnapshot.docs) doc.id: doc.data()
    };

    final dailyCalories = <int>[];
    final dailyWater = <int>[];
    final dailySteps = <int>[];
    final dailyWorkouts = <int>[];

    for (final day in dates) {
      final id = _dateId(day);
      final data = docsById[id] ?? <String, dynamic>{};

      dailyCalories.add(_toInt(data['totalCalories']));
      dailyWater.add(_toInt(data['totalWaterMl']));
      dailySteps.add(_toInt(data['totalSteps']));
      dailyWorkouts.add(_toInt(data['workoutsCount']));
    }

    final totalCalories =
        dailyCalories.fold<int>(0, (p, e) => p + e);
    final totalWaterMl =
        dailyWater.fold<int>(0, (p, e) => p + e);
    final totalSteps =
        dailySteps.fold<int>(0, (p, e) => p + e);
    final totalWorkouts =
        dailyWorkouts.fold<int>(0, (p, e) => p + e);

    final count = dates.length.toDouble();

    final stats = WeeklyStats(
      weekStart: weekStart,
      dates: dates,
      dailyCalories: dailyCalories,
      dailyWaterMl: dailyWater,
      dailySteps: dailySteps,
      dailyWorkouts: dailyWorkouts,
      totalCalories: totalCalories,
      averageCalories: count == 0 ? 0 : totalCalories / count,
      totalWaterMl: totalWaterMl,
      averageWaterMl: count == 0 ? 0 : totalWaterMl / count,
      totalSteps: totalSteps,
      averageSteps: count == 0 ? 0 : totalSteps / count,
      totalWorkouts: totalWorkouts,
      averageWorkouts:
          count == 0 ? 0 : totalWorkouts / count,
    );

    return stats;
  }

  Stream<WeeklyStats> watchWeeklyStats(
    String uid,
    DateTime dateInWeek,
  ) {
    final weekStart = getWeekStart(dateInWeek);
    final dates = getWeekDates(dateInWeek);
    final ids = dates.map(_dateId).toList();

    return _daysCollection(uid).snapshots().map((snapshot) {
      final docsById = {
        for (final doc in snapshot.docs) doc.id: doc.data()
      };

      final dailyCalories = <int>[];
      final dailyWater = <int>[];
      final dailySteps = <int>[];
      final dailyWorkouts = <int>[];

      for (final id in ids) {
        final data = docsById[id] ?? <String, dynamic>{};
        dailyCalories.add(_toInt(data['totalCalories']));
        dailyWater.add(_toInt(data['totalWaterMl']));
        dailySteps.add(_toInt(data['totalSteps']));
        dailyWorkouts.add(_toInt(data['workoutsCount']));
      }

      final totalCalories =
          dailyCalories.fold<int>(0, (p, e) => p + e);
      final totalWaterMl =
          dailyWater.fold<int>(0, (p, e) => p + e);
      final totalSteps =
          dailySteps.fold<int>(0, (p, e) => p + e);
      final totalWorkouts =
          dailyWorkouts.fold<int>(0, (p, e) => p + e);

      final count = dates.length.toDouble();

      return WeeklyStats(
        weekStart: weekStart,
        dates: dates,
        dailyCalories: dailyCalories,
        dailyWaterMl: dailyWater,
        dailySteps: dailySteps,
        dailyWorkouts: dailyWorkouts,
        totalCalories: totalCalories,
        averageCalories:
            count == 0 ? 0 : totalCalories / count,
        totalWaterMl: totalWaterMl,
        averageWaterMl:
            count == 0 ? 0 : totalWaterMl / count,
        totalSteps: totalSteps,
        averageSteps:
            count == 0 ? 0 : totalSteps / count,
        totalWorkouts: totalWorkouts,
        averageWorkouts:
            count == 0 ? 0 : totalWorkouts / count,
      );
    });
  }

  // ---------- Monthly aggregation ----------

  Future<MonthlyStats> getMonthlyStats(
    String uid,
    DateTime dateInMonth,
  ) async {
    final monthStart = getMonthStart(dateInMonth);
    final daysInMonth = getDaysInMonth(monthStart);

    final docsSnapshot = await _daysCollection(uid).get();
    final docsById = {
      for (final doc in docsSnapshot.docs) doc.id: doc.data()
    };

    final dailyCalories = <int>[];
    final dailyWater = <int>[];
    final dailySteps = <int>[];
    final dailyWorkouts = <int>[];

    for (int day = 0; day < daysInMonth; day++) {
      final currentDate =
          monthStart.add(Duration(days: day));
      final id = _dateId(currentDate);
      final data = docsById[id] ?? <String, dynamic>{};

      dailyCalories.add(_toInt(data['totalCalories']));
      dailyWater.add(_toInt(data['totalWaterMl']));
      dailySteps.add(_toInt(data['totalSteps']));
      dailyWorkouts.add(_toInt(data['workoutsCount']));
    }

    final totalCalories =
        dailyCalories.fold<int>(0, (p, e) => p + e);
    final totalWaterMl =
        dailyWater.fold<int>(0, (p, e) => p + e);
    final totalSteps =
        dailySteps.fold<int>(0, (p, e) => p + e);
    final totalWorkouts =
        dailyWorkouts.fold<int>(0, (p, e) => p + e);

    final count = daysInMonth.toDouble();

    return MonthlyStats(
      monthStart: monthStart,
      daysInMonth: daysInMonth,
      dailyCalories: dailyCalories,
      dailyWaterMl: dailyWater,
      dailySteps: dailySteps,
      dailyWorkouts: dailyWorkouts,
      totalCalories: totalCalories,
      averageCalories:
          count == 0 ? 0 : totalCalories / count,
      totalWaterMl: totalWaterMl,
      averageWaterMl:
          count == 0 ? 0 : totalWaterMl / count,
      totalSteps: totalSteps,
      averageSteps:
          count == 0 ? 0 : totalSteps / count,
      totalWorkouts: totalWorkouts,
      averageWorkouts:
          count == 0 ? 0 : totalWorkouts / count,
    );
  }

  Stream<MonthlyStats> watchMonthlyStats(
    String uid,
    DateTime dateInMonth,
  ) {
    final monthStart = getMonthStart(dateInMonth);
    final daysInMonth = getDaysInMonth(monthStart);

    return _daysCollection(uid).snapshots().map((snapshot) {
      final docsById = {
        for (final doc in snapshot.docs) doc.id: doc.data()
      };

      final dailyCalories = <int>[];
      final dailyWater = <int>[];
      final dailySteps = <int>[];
      final dailyWorkouts = <int>[];

      for (int day = 0; day < daysInMonth; day++) {
        final currentDate =
            monthStart.add(Duration(days: day));
        final id = _dateId(currentDate);
        final data = docsById[id] ?? <String, dynamic>{};

        dailyCalories.add(_toInt(data['totalCalories']));
        dailyWater.add(_toInt(data['totalWaterMl']));
        dailySteps.add(_toInt(data['totalSteps']));
        dailyWorkouts.add(_toInt(data['workoutsCount']));
      }

      final totalCalories =
          dailyCalories.fold<int>(0, (p, e) => p + e);
      final totalWaterMl =
          dailyWater.fold<int>(0, (p, e) => p + e);
      final totalSteps =
          dailySteps.fold<int>(0, (p, e) => p + e);
      final totalWorkouts =
          dailyWorkouts.fold<int>(0, (p, e) => p + e);

      final count = daysInMonth.toDouble();

      return MonthlyStats(
        monthStart: monthStart,
        daysInMonth: daysInMonth,
        dailyCalories: dailyCalories,
        dailyWaterMl: dailyWater,
        dailySteps: dailySteps,
        dailyWorkouts: dailyWorkouts,
        totalCalories: totalCalories,
        averageCalories:
            count == 0 ? 0 : totalCalories / count,
        totalWaterMl: totalWaterMl,
        averageWaterMl:
            count == 0 ? 0 : totalWaterMl / count,
        totalSteps: totalSteps,
        averageSteps:
            count == 0 ? 0 : totalSteps / count,
        totalWorkouts: totalWorkouts,
        averageWorkouts:
            count == 0 ? 0 : totalWorkouts / count,
      );
    });
  }

  // ---------- Achievements & streaks (basic, local) ----------

  Future<List<Achievement>> getAchievements(
    String uid,
  ) async {
    // Look at last 30 days
    final now = DateTime.now();
    final monthAgo = now.subtract(const Duration(days: 30));

    final snapshot = await _daysCollection(uid).get();
    final docs = snapshot.docs.where((doc) {
      // doc.id is yyyy-MM-dd
      final parts = doc.id.split('-');
      if (parts.length != 3) return false;
      final year = int.tryParse(parts[0]) ?? 0;
      final month = int.tryParse(parts[1]) ?? 1;
      final day = int.tryParse(parts[2]) ?? 1;
      final date = DateTime(year, month, day);
      return !date.isBefore(monthAgo) &&
          !date.isAfter(now);
    }).toList();

    docs.sort((a, b) => a.id.compareTo(b.id));

    int hydrationStreak = 0;
    int stepsStreak = 0;
    int workoutStreak = 0;

    int currentHydration = 0;
    int currentStepsStreak = 0;
    int currentWorkoutStreak = 0;

    const hydrationGoalMl = 2000;
    const stepsGoal = 8000;
    const workoutsGoalPerDay = 1;

    DateTime? hydrationLastDate;
    DateTime? stepsLastDate;
    DateTime? workoutLastDate;

    DateTime? previousDate;

    for (final doc in docs) {
      final parts = doc.id.split('-');
      final year = int.tryParse(parts[0]) ?? 0;
      final month = int.tryParse(parts[1]) ?? 1;
      final day = int.tryParse(parts[2]) ?? 1;
      final date = DateTime(year, month, day);
      final data = doc.data();

      // If days are not consecutive, reset daily streak counters.
      if (previousDate != null &&
          date.difference(previousDate!).inDays > 1) {
        currentHydration = 0;
        currentStepsStreak = 0;
        currentWorkoutStreak = 0;
      }

      final water = _toInt(data['totalWaterMl']);
      final steps = _toInt(data['totalSteps']);
      final workouts = _toInt(data['workoutsCount']);

      // Hydration streak
      if (water >= hydrationGoalMl) {
        currentHydration++;
        hydrationLastDate = date;
      } else {
        currentHydration = 0;
      }
      hydrationStreak =
          currentHydration > hydrationStreak
              ? currentHydration
              : hydrationStreak;

      // Steps streak
      if (steps >= stepsGoal) {
        currentStepsStreak++;
        stepsLastDate = date;
      } else {
        currentStepsStreak = 0;
      }
      stepsStreak = currentStepsStreak > stepsStreak
          ? currentStepsStreak
          : stepsStreak;

      // Workout streak
      if (workouts >= workoutsGoalPerDay) {
        currentWorkoutStreak++;
        workoutLastDate = date;
      } else {
        currentWorkoutStreak = 0;
      }
      workoutStreak =
          currentWorkoutStreak > workoutStreak
              ? currentWorkoutStreak
              : workoutStreak;

      previousDate = date;
    }

    final achievements = <Achievement>[
      Achievement(
        id: 'hydration_streak',
        name: 'Hydration Streak',
        description:
            'Number of days in a row you hit your hydration goal.',
        iconName: 'water',
        earnedDate: hydrationLastDate,
        earned: hydrationStreak >= 3,
      ),
      Achievement(
        id: 'steps_streak',
        name: 'Steps Streak',
        description:
            'Number of days in a row you hit your step goal.',
        iconName: 'steps',
        earnedDate: stepsLastDate,
        earned: stepsStreak >= 3,
      ),
      Achievement(
        id: 'workout_streak',
        name: 'Workout Streak',
        description:
            'Number of days in a row you logged a workout.',
        iconName: 'workout',
        earnedDate: workoutLastDate,
        earned: workoutStreak >= 3,
      ),
    ];

    return achievements;
  }
}
