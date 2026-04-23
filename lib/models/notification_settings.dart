import 'package:flutter/foundation.dart';

class NotificationSettings {
  final bool water;
  final bool medication;
  final bool workout;
  final bool general;

  const NotificationSettings({
    required this.water,
    required this.medication,
    required this.workout,
    required this.general,
  });

  factory NotificationSettings.defaults() {
    return const NotificationSettings(
      water: true,
      medication: true,
      workout: true,
      general: true,
    );
  }

  NotificationSettings copyWith({
    bool? water,
    bool? medication,
    bool? workout,
    bool? general,
  }) {
    return NotificationSettings(
      water: water ?? this.water,
      medication: medication ?? this.medication,
      workout: workout ?? this.workout,
      general: general ?? this.general,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'water': water,
      'medication': medication,
      'workout': workout,
      'general': general,
    };
  }

  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    return NotificationSettings(
      water: map['water'] as bool? ?? true,
      medication: map['medication'] as bool? ?? true,
      workout: map['workout'] as bool? ?? true,
      general: map['general'] as bool? ?? true,
    );
  }

  
}
