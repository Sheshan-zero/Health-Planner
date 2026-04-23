import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:health_planner/models/user_profile.dart';
import 'package:health_planner/models/health_goals.dart';
import 'package:health_planner/models/notification_settings.dart';
import 'package:health_planner/models/connected_device.dart';

class FirestoreUserService {
  FirestoreUserService._internal();

  static final FirestoreUserService _instance =
      FirestoreUserService._internal();

  factory FirestoreUserService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _users.doc(uid);
  }

  // ---------- User profile CRUD ----------

  /// Create or update a user profile.
  /// [goals] is optional, so existing code that only passes [profile]
  /// continues to compile and work.
  Future<void> createUserProfile(
    UserProfile profile, [
    HealthGoals? goals,
  ]) async {
    final docRef = _userDoc(profile.uid);

    final Map<String, dynamic> data = {
      'profile': profile.toMap(),
      'onboardingCompleted': profile.onboardingCompleted,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (goals != null) {
      data['healthGoals'] = goals.toMap();
    }

    // Only set createdAt if the document doesn't exist yet
    final existing = await docRef.get();
    if (!existing.exists) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }

    await docRef.set(
      data,
      SetOptions(merge: true),
    );
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      final snapshot = await _userDoc(uid).get();
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) return null;

      final profileMap =
          (data['profile'] as Map<String, dynamic>?) ?? {};
      final onboardingCompleted =
          data['onboardingCompleted'] as bool? ?? false;

      final profile = UserProfile.fromMap(uid, profileMap)
          .copyWith(onboardingCompleted: onboardingCompleted);
      return profile;
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('getUserProfile error: $e');
      rethrow;
    }
  }

  Stream<UserProfile?> userProfileStream(String uid) {
    return _userDoc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      final data = snapshot.data() ?? {};
      final profileMap =
          (data['profile'] as Map<String, dynamic>?) ?? {};
      final onboardingCompleted =
          data['onboardingCompleted'] as bool? ?? false;
      return UserProfile.fromMap(uid, profileMap)
          .copyWith(onboardingCompleted: onboardingCompleted);
    });
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    final docRef = _userDoc(profile.uid);
    await docRef.set(
      {
        'profile': profile.toMap(),
        'onboardingCompleted': profile.onboardingCompleted,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> markOnboardingComplete(String uid) async {
    final docRef = _userDoc(uid);
    await docRef.set(
      {
        'onboardingCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  // ---------- Health goals ----------

  Future<void> saveHealthGoals(
    String uid,
    HealthGoals goals,
  ) async {
    final docRef = _userDoc(uid);
    await docRef.set(
      {
        'healthGoals': goals.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<HealthGoals?> getHealthGoals(String uid) async {
    try {
      final snapshot = await _userDoc(uid).get();
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) return null;
      final goalsMap =
          (data['healthGoals'] as Map<String, dynamic>?) ?? {};
      if (goalsMap.isEmpty) return null;
      return HealthGoals.fromMap(goalsMap);
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('getHealthGoals error: $e');
      rethrow;
    }
  }

  // ---------- Notification settings ----------

  Future<NotificationSettings> fetchNotificationSettings(
    String uid,
  ) async {
    try {
      final snapshot = await _userDoc(uid).get();
      final data = snapshot.data();
      if (data == null) {
        return NotificationSettings.defaults();
      }
      final settingsMap =
          (data['settings'] as Map<String, dynamic>?) ?? {};
      final notifMap =
          (settingsMap['notifications'] as Map<String, dynamic>?) ??
              {};
      if (notifMap.isEmpty) {
        return NotificationSettings.defaults();
      }
      return NotificationSettings.fromMap(notifMap);
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('fetchNotificationSettings error: $e');
      return NotificationSettings.defaults();
    }
  }

  Future<void> saveNotificationSettings(
    String uid,
    NotificationSettings settings,
  ) async {
    final docRef = _userDoc(uid);
    await docRef.set(
      {
        'settings': {
          'notifications': settings.toMap(),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  // ---------- Connected devices ----------

  Future<List<ConnectedDevice>> fetchDevices(String uid) async {
    try {
      final snapshot = await _userDoc(uid).get();
      final data = snapshot.data();
      if (data == null) return [];
      final rawList =
          (data['connectedDevices'] as List<dynamic>?) ??
              <dynamic>[];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(ConnectedDevice.fromMap)
          .toList();
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('fetchDevices error: $e');
      return [];
    }
  }

  Future<void> addDevice(
    String uid,
    ConnectedDevice device,
  ) async {
    final docRef = _userDoc(uid);

    final newDeviceMap = device
        .copyWith(
          id: device.id.isEmpty
              ? _db.collection('_').doc().id
              : device.id,
          createdAt: DateTime.now(),
        )
        .toMap();

    await docRef.set(
      {
        'connectedDevices':
            FieldValue.arrayUnion([newDeviceMap]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> removeDevice(
    String uid,
    String deviceId,
  ) async {
    final docRef = _userDoc(uid);
    final snapshot = await docRef.get();
    final data = snapshot.data();
    if (data == null) return;

    final rawList =
        (data['connectedDevices'] as List<dynamic>?) ??
            <dynamic>[];
    final devices = rawList
        .whereType<Map<String, dynamic>>()
        .toList();

    devices.removeWhere((d) => d['id'] == deviceId);

    await docRef.set(
      {
        'connectedDevices': devices,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
