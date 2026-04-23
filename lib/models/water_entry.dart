import 'package:cloud_firestore/cloud_firestore.dart';

class WaterEntry {
  final String? id;
  final int amountMl;
  final DateTime? createdAt;

  WaterEntry({
    this.id,
    required this.amountMl,
    this.createdAt,
  });

  WaterEntry copyWith({
    String? id,
    int? amountMl,
    DateTime? createdAt,
  }) {
    return WaterEntry(
      id: id ?? this.id,
      amountMl: amountMl ?? this.amountMl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory WaterEntry.fromMap(Map<String, dynamic> map) {
    DateTime? _toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return WaterEntry(
      id: map['id'] as String?,
      amountMl: _toInt(map['amountMl']),
      createdAt: _toDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amountMl': amountMl,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : null,
    }..removeWhere((key, value) => value == null);
  }
}
