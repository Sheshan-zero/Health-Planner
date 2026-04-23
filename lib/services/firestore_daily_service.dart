import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:health_planner/models/daily_overview.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreDailyService {
  FirestoreDailyService._internal();

  static final FirestoreDailyService _instance =
      FirestoreDailyService._internal();
  factory FirestoreDailyService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Root collection for daily data: dailyData/{uid}/days/{dateId}
  DocumentReference<Map<String, dynamic>> _userDailyRoot(String uid) {
    return _db.collection('dailyData').doc(uid);
  }

  DocumentReference<Map<String, dynamic>> _dayDoc(
    String uid,
    String dateId,
  ) {
    return _userDailyRoot(uid).collection('days').doc(dateId);
  }

  String getTodayDateId() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd').format(now);
  }

  Future<DailyOverview> getOrCreateTodayOverview(String uid) async {
    final dateId = getTodayDateId();
    final docRef = _dayDoc(uid, dateId);
    final snapshot = await docRef.get();

    if (snapshot.exists) {
      final data = snapshot.data() ?? <String, dynamic>{};
      return DailyOverview.fromMap(
        uid: uid,
        dateId: dateId,
        map: data,
      );
    }

    // Create with default zero values
    final overview = DailyOverview(uid: uid, dateId: dateId);

    try {
      await docRef.set({
        ...overview.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('getOrCreateTodayOverview error: $e');
      throw Exception('Failed to create today\'s overview: ${e.message}');
    } catch (e) {
      // ignore: avoid_print
      print('getOrCreateTodayOverview unknown error: $e');
      throw Exception('Failed to create today\'s overview.');
    }

    return overview;
  }

  /// Real-time updates for today's overview.
  /// If the document doesn't exist yet, we treat it as all zeros.
  Stream<DailyOverview?> watchTodayOverview(String uid) {
    final dateId = getTodayDateId();
    final docRef = _dayDoc(uid, dateId);

    return docRef.snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return DailyOverview(uid: uid, dateId: dateId);
      }
      final data = snapshot.data() ?? <String, dynamic>{};
      return DailyOverview.fromMap(
        uid: uid,
        dateId: dateId,
        map: data,
      );
    });
  }

  
}
