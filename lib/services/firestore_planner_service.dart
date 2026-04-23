import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:health_planner/models/meal_entry.dart';
import 'package:health_planner/models/water_entry.dart';
import 'package:health_planner/models/workout_entry.dart';
import 'package:health_planner/models/medication_entry.dart';

class FirestorePlannerService {
  FirestorePlannerService._internal();

  static final FirestorePlannerService _instance =
      FirestorePlannerService._internal();
  factory FirestorePlannerService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDailyRoot(String uid) {
    return _db.collection('dailyData').doc(uid);
  }

  DocumentReference<Map<String, dynamic>> _dayDoc(
    String uid,
    String dateId,
  ) {
    return _userDailyRoot(uid).collection('days').doc(dateId);
  }

  String dateIdFromDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // ---------- Helpers ----------

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  List<MealEntry> _parseMeals(List<dynamic>? raw) {
    final list = raw ?? <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(MealEntry.fromMap)
        .toList();
  }

  List<WaterEntry> _parseWater(List<dynamic>? raw) {
    final list = raw ?? <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WaterEntry.fromMap)
        .toList();
  }

  List<WorkoutEntry> _parseWorkouts(List<dynamic>? raw) {
    final list = raw ?? <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WorkoutEntry.fromMap)
        .toList();
  }

  List<MedicationEntry> _parseMedication(List<dynamic>? raw) {
    final list = raw ?? <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(MedicationEntry.fromMap)
        .toList();
  }

  Map<String, dynamic> _buildDailyUpdates({
    required List<MealEntry> meals,
    required List<WaterEntry> water,
    required List<WorkoutEntry> workouts,
    required List<MedicationEntry> medication,
    required int totalStepsExisting,
  }) {
    int totalCaloriesFromMeals = 0;
    int totalProtein = 0;
    int totalCarbs = 0;
    int totalFat = 0;
    int totalWaterMl = 0;
    int workoutsCount = 0;
    int caloriesBurnedTotal = 0;

    for (final m in meals) {
      totalCaloriesFromMeals += m.calories;
      totalProtein += m.protein;
      totalCarbs += m.carbs;
      totalFat += m.fat;
    }

    for (final w in water) {
      totalWaterMl += w.amountMl;
    }

    for (final w in workouts) {
      workoutsCount++;
      caloriesBurnedTotal += w.caloriesBurned ?? 0;
    }

    final int mealsCount = meals.length;
    final int netCalories =
        totalCaloriesFromMeals - caloriesBurnedTotal;

    return <String, dynamic>{
      'meals': meals.map((m) => m.toMap()).toList(),
      'water': water.map((w) => w.toMap()).toList(),
      'workouts': workouts.map((w) => w.toMap()).toList(),
      'medication': medication.map((m) => m.toMap()).toList(),
      'totalCalories': netCalories,
      'totalProtein': totalProtein,
      'totalCarbs': totalCarbs,
      'totalFat': totalFat,
      'totalWaterMl': totalWaterMl,
      'totalSteps': totalStepsExisting,
      'workoutsCount': workoutsCount,
      'mealsCount': mealsCount,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // ---------- Meals ----------

  Future<List<MealEntry>> getMeals(
    String uid,
    String dateId,
  ) async {
    try {
      final doc = await _dayDoc(uid, dateId).get();
      if (!doc.exists) return [];
      final data = doc.data() ?? {};
      return _parseMeals(data['meals'] as List?);
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('getMeals error: $e');
      throw Exception('Failed to load meals: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('getMeals unknown error: $e');
      throw Exception('Failed to load meals.');
    }
  }

  Future<void> addMeal(
    String uid,
    String dateId,
    MealEntry meal,
  ) async {
    final docRef = _dayDoc(uid, dateId);

    try {
      final snapshot = await docRef.get();
      final data = snapshot.data() ?? <String, dynamic>{};

      final meals = _parseMeals(data['meals'] as List?);
      final water = _parseWater(data['water'] as List?);
      final workouts = _parseWorkouts(data['workouts'] as List?);
      final medication =
          _parseMedication(data['medication'] as List?);

      final newMeal = meal.copyWith(
        id: _db.collection('_').doc().id,
        createdAt: DateTime.now(),
      );
      meals.add(newMeal);

      final totalSteps = _toInt(data['totalSteps']);

      final updates = _buildDailyUpdates(
        meals: meals,
        water: water,
        workouts: workouts,
        medication: medication,
        totalStepsExisting: totalSteps,
      );

      if (!snapshot.exists) {
        updates['createdAt'] = FieldValue.serverTimestamp();
      }

      await docRef.set(updates, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('addMeal error: $e');
      throw Exception('Failed to add meal: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('addMeal unknown error: $e');
      throw Exception('Failed to add meal.');
    }
  }

  Future<void> deleteMeal(
    String uid,
    String dateId,
    String mealId,
  ) async {
    final docRef = _dayDoc(uid, dateId);

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists) return;

      final data = snapshot.data() ?? <String, dynamic>{};

      final meals = _parseMeals(data['meals'] as List?)
          .where((m) => m.id != mealId)
          .toList();
      final water = _parseWater(data['water'] as List?);
      final workouts = _parseWorkouts(data['workouts'] as List?);
      final medication =
          _parseMedication(data['medication'] as List?);

      final totalSteps = _toInt(data['totalSteps']);

      final updates = _buildDailyUpdates(
        meals: meals,
        water: water,
        workouts: workouts,
        medication: medication,
        totalStepsExisting: totalSteps,
      );

      await docRef.set(updates, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('deleteMeal error: $e');
      throw Exception('Failed to delete meal: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('deleteMeal unknown error: $e');
      throw Exception('Failed to delete meal.');
    }
  }

  // ---------- Water ----------

  Future<List<WaterEntry>> getWater(
    String uid,
    String dateId,
  ) async {
    try {
      final doc = await _dayDoc(uid, dateId).get();
      if (!doc.exists) return [];
      final data = doc.data() ?? {};
      return _parseWater(data['water'] as List?);
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('getWater error: $e');
      throw Exception('Failed to load water entries: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('getWater unknown error: $e');
      throw Exception('Failed to load water entries.');
    }
  }

  Future<void> addWater(
    String uid,
    String dateId,
    WaterEntry entry,
  ) async {
    final docRef = _dayDoc(uid, dateId);

    try {
      final snapshot = await docRef.get();
      final data = snapshot.data() ?? <String, dynamic>{};

      final meals = _parseMeals(data['meals'] as List?);
      final water = _parseWater(data['water'] as List?);
      final workouts = _parseWorkouts(data['workouts'] as List?);
      final medication =
          _parseMedication(data['medication'] as List?);

      final newEntry = entry.copyWith(
        id: _db.collection('_').doc().id,
        createdAt: DateTime.now(),
      );
      water.add(newEntry);

      final totalSteps = _toInt(data['totalSteps']);

      final updates = _buildDailyUpdates(
        meals: meals,
        water: water,
        workouts: workouts,
        medication: medication,
        totalStepsExisting: totalSteps,
      );

      if (!snapshot.exists) {
        updates['createdAt'] = FieldValue.serverTimestamp();
      }

      await docRef.set(updates, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('addWater error: $e');
      throw Exception('Failed to add water: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('addWater unknown error: $e');
      throw Exception('Failed to add water.');
    }
  }

  Future<void> deleteWater(
    String uid,
    String dateId,
    String entryId,
  ) async {
    final docRef = _dayDoc(uid, dateId);

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists) return;

      final data = snapshot.data() ?? <String, dynamic>{};

      final meals = _parseMeals(data['meals'] as List?);
      final water = _parseWater(data['water'] as List?)
          .where((e) => e.id != entryId)
          .toList();
      final workouts = _parseWorkouts(data['workouts'] as List?);
      final medication =
          _parseMedication(data['medication'] as List?);

      final totalSteps = _toInt(data['totalSteps']);

      final updates = _buildDailyUpdates(
        meals: meals,
        water: water,
        workouts: workouts,
        medication: medication,
        totalStepsExisting: totalSteps,
      );

      await docRef.set(updates, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('deleteWater error: $e');
      throw Exception('Failed to delete water entry: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('deleteWater unknown error: $e');
      throw Exception('Failed to delete water entry.');
    }
  }

  // ---------- Workouts ----------

  Future<List<WorkoutEntry>> getWorkouts(
    String uid,
    String dateId,
  ) async {
    try {
      final doc = await _dayDoc(uid, dateId).get();
      if (!doc.exists) return [];
      final data = doc.data() ?? {};
      return _parseWorkouts(data['workouts'] as List?);
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('getWorkouts error: $e');
      throw Exception('Failed to load workouts: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('getWorkouts unknown error: $e');
      throw Exception('Failed to load workouts.');
    }
  }

  Future<void> addWorkout(
    String uid,
    String dateId,
    WorkoutEntry workout,
  ) async {
    final docRef = _dayDoc(uid, dateId);

    try {
      final snapshot = await docRef.get();
      final data = snapshot.data() ?? <String, dynamic>{};

      final meals = _parseMeals(data['meals'] as List?);
      final water = _parseWater(data['water'] as List?);
      final workouts = _parseWorkouts(data['workouts'] as List?);
      final medication =
          _parseMedication(data['medication'] as List?);

      final newWorkout = workout.copyWith(
        id: _db.collection('_').doc().id,
        createdAt: DateTime.now(),
      );
      workouts.add(newWorkout);

      final totalSteps = _toInt(data['totalSteps']);

      final updates = _buildDailyUpdates(
        meals: meals,
        water: water,
        workouts: workouts,
        medication: medication,
        totalStepsExisting: totalSteps,
      );

      if (!snapshot.exists) {
        updates['createdAt'] = FieldValue.serverTimestamp();
      }

      await docRef.set(updates, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('addWorkout error: $e');
      throw Exception('Failed to add workout: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('addWorkout unknown error: $e');
      throw Exception('Failed to add workout.');
    }
  }

  Future<void> deleteWorkout(
    String uid,
    String dateId,
    String workoutId,
  ) async {
    final docRef = _dayDoc(uid, dateId);

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists) return;

      final data = snapshot.data() ?? <String, dynamic>{};

      final meals = _parseMeals(data['meals'] as List?);
      final water = _parseWater(data['water'] as List?);
      final workouts = _parseWorkouts(data['workouts'] as List?)
          .where((w) => w.id != workoutId)
          .toList();
      final medication =
          _parseMedication(data['medication'] as List?);

      final totalSteps = _toInt(data['totalSteps']);

      final updates = _buildDailyUpdates(
        meals: meals,
        water: water,
        workouts: workouts,
        medication: medication,
        totalStepsExisting: totalSteps,
      );

      await docRef.set(updates, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('deleteWorkout error: $e');
      throw Exception('Failed to delete workout: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('deleteWorkout unknown error: $e');
      throw Exception('Failed to delete workout.');
    }
  }

  // ---------- Medication ----------

  Future<List<MedicationEntry>> getMedication(
    String uid,
    String dateId,
  ) async {
    try {
      final doc = await _dayDoc(uid, dateId).get();
      if (!doc.exists) return [];
      final data = doc.data() ?? {};
      return _parseMedication(data['medication'] as List?);
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('getMedication error: $e');
      throw Exception('Failed to load medication: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('getMedication unknown error: $e');
      throw Exception('Failed to load medication.');
    }
  }

  Future<void> addMedication(
    String uid,
    String dateId,
    MedicationEntry entry,
  ) async {
    final docRef = _dayDoc(uid, dateId);

    try {
      final snapshot = await docRef.get();
      final data = snapshot.data() ?? <String, dynamic>{};

      final meals = _parseMeals(data['meals'] as List?);
      final water = _parseWater(data['water'] as List?);
      final workouts = _parseWorkouts(data['workouts'] as List?);
      final medication =
          _parseMedication(data['medication'] as List?);

      final newEntry = entry.copyWith(
        id: _db.collection('_').doc().id,
        createdAt: DateTime.now(),
      );
      medication.add(newEntry);

      final totalSteps = _toInt(data['totalSteps']);

      final updates = _buildDailyUpdates(
        meals: meals,
        water: water,
        workouts: workouts,
        medication: medication,
        totalStepsExisting: totalSteps,
      );

      if (!snapshot.exists) {
        updates['createdAt'] = FieldValue.serverTimestamp();
      }

      await docRef.set(updates, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('addMedication error: $e');
      throw Exception('Failed to add medication: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('addMedication unknown error: $e');
      throw Exception('Failed to add medication.');
    }
  }

  Future<void> deleteMedication(
    String uid,
    String dateId,
    String medicationId,
  ) async {
    final docRef = _dayDoc(uid, dateId);

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists) return;

      final data = snapshot.data() ?? <String, dynamic>{};

      final meals = _parseMeals(data['meals'] as List?);
      final water = _parseWater(data['water'] as List?);
      final workouts = _parseWorkouts(data['workouts'] as List?);
      final medication = _parseMedication(data['medication'] as List?)
          .where((m) => m.id != medicationId)
          .toList();

      final totalSteps = _toInt(data['totalSteps']);

      final updates = _buildDailyUpdates(
        meals: meals,
        water: water,
        workouts: workouts,
        medication: medication,
        totalStepsExisting: totalSteps,
      );

      await docRef.set(updates, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('deleteMedication error: $e');
      throw Exception('Failed to delete medication: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('deleteMedication unknown error: $e');
      throw Exception('Failed to delete medication.');
    }
  }
}
