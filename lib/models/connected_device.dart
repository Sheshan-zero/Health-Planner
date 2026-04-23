import 'package:flutter/foundation.dart';

class ConnectedDevice {
  final String id;
  final String name;
  final String type;
  final DateTime? createdAt;

  const ConnectedDevice({
    required this.id,
    required this.name,
    required this.type,
    this.createdAt,
  });

  ConnectedDevice copyWith({
    String? id,
    String? name,
    String? type,
    DateTime? createdAt,
  }) {
    return ConnectedDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory ConnectedDevice.fromMap(Map<String, dynamic> map) {
    return ConnectedDevice(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      type: map['type'] as String? ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
