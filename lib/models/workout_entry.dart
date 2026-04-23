import 'package:cloud_firestore/cloud_firestore.dart';

class WorkoutEntry {
  final String? id;
  final String type;        // e.g. "Running"
  final int durationMin;    // minutes
  final int? caloriesBurned;
  final DateTime? createdAt;

  WorkoutEntry({
    this.id,
    required this.type,
    required this.durationMin,
    this.caloriesBurned,
    this.createdAt,
  });

  WorkoutEntry copyWith({
    String? id,
    String? type,
    int? durationMin,
    int? caloriesBurned,
    DateTime? createdAt,
  }) {
    return WorkoutEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      durationMin: durationMin ?? this.durationMin,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory WorkoutEntry.fromMap(Map<String, dynamic> map) {
    DateTime? _toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    int? _toIntNullable(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return WorkoutEntry(
      id: map['id'] as String?,
      type: (map['type'] as String?) ?? '',
      durationMin: _toInt(map['durationMin']),
      caloriesBurned: _toIntNullable(map['caloriesBurned']),
      createdAt: _toDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'durationMin': durationMin,
      'caloriesBurned': caloriesBurned,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : null,
    }..removeWhere((key, value) => value == null);
  }
}
