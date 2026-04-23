import 'package:cloud_firestore/cloud_firestore.dart';

class MedicationEntry {
  final String? id;
  final String name;
  final String dosage;
  final String timeString; // e.g. "08:00 AM"
  final DateTime? createdAt;

  MedicationEntry({
    this.id,
    required this.name,
    required this.dosage,
    required this.timeString,
    this.createdAt,
  });

  MedicationEntry copyWith({
    String? id,
    String? name,
    String? dosage,
    String? timeString,
    DateTime? createdAt,
  }) {
    return MedicationEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      timeString: timeString ?? this.timeString,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory MedicationEntry.fromMap(Map<String, dynamic> map) {
    DateTime? _toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return MedicationEntry(
      id: map['id'] as String?,
      name: (map['name'] as String?) ?? '',
      dosage: (map['dosage'] as String?) ?? '',
      timeString: (map['time'] as String?) ?? '',
      createdAt: _toDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'time': timeString,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : null,
    }..removeWhere((key, value) => value == null);
  }
}
