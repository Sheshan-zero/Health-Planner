import 'package:flutter/foundation.dart';

class Achievement {
  final String id;
  final String name;
  final String description;
  final String? iconName;
  final DateTime? earnedDate;
  final bool earned;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    this.iconName,
    this.earnedDate,
    required this.earned,
  });

  Achievement copyWith({
    String? id,
    String? name,
    String? description,
    String? iconName,
    DateTime? earnedDate,
    bool? earned,
  }) {
    return Achievement(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      earnedDate: earnedDate ?? this.earnedDate,
      earned: earned ?? this.earned,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconName': iconName,
      'earnedDate': earnedDate?.toIso8601String(),
      'earned': earned,
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      iconName: map['iconName'] as String?,
      earnedDate: map['earnedDate'] != null
          ? DateTime.parse(map['earnedDate'] as String)
          : null,
      earned: map['earned'] as bool? ?? false,
    );
  }
}
