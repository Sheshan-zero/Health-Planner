import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_planner/models/onboarding_data.dart';
import 'package:health_planner/models/user_profile.dart';

class FirestoreService {
  FirestoreService._internal();

  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  Future<void> createInitialUserProfile({
    required String uid,
    required String fullName,
    required String email,
  }) async {
    await _usersRef.doc(uid).set({
      'fullName': fullName,
      'email': email,
      'onboardingCompleted': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return UserProfile.fromMap(uid, data);
  }

  Future<void> saveOnboardingData({
    required String uid,
    required OnboardingData data,
  }) async {
    final Map<String, dynamic> updateData = {
      'birthDate': data.birthDate != null
          ? Timestamp.fromDate(data.birthDate!)
          : null,
      'gender': data.gender,
      'weightKg': data.weightKg,
      'heightCm': data.heightCm,
      'dailyCaloriesTarget': data.dailyCaloriesTarget,
      'dailyProteinTarget': data.dailyProteinTarget,
      'dailyCarbTarget': data.dailyCarbTarget,
      'dailyFatTarget': data.dailyFatTarget,
      'dailyWaterTargetLiters': data.dailyWaterTargetLiters,
      'dailyStepGoal': data.dailyStepGoal,
      'weeklyWorkoutSessions': data.weeklyWorkoutSessions,
      'onboardingCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    updateData.removeWhere((key, value) => value == null);

    await _usersRef.doc(uid).set(updateData, SetOptions(merge: true));
  }
}
