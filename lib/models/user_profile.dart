import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String? fullName;
  final String? email;

  final DateTime? birthDate;
  final String? gender;
  final double? weightKg;
  final double? heightCm;

  final bool onboardingCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfile({
    required this.uid,
    this.fullName,
    this.email,
    this.birthDate,
    this.gender,
    this.weightKg,
    this.heightCm,
    this.onboardingCompleted = false,
    this.createdAt,
    this.updatedAt,
  });

  UserProfile copyWith({
    String? uid,
    String? fullName,
    String? email,
    DateTime? birthDate,
    String? gender,
    double? weightKg,
    double? heightCm,
    bool? onboardingCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      onboardingCompleted:
          onboardingCompleted ?? this.onboardingCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Creates a UserProfile from the nested "profile" map in Firestore.
  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    DateTime? _toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    double? _toDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    return UserProfile(
      uid: uid,
      fullName: map['fullName'] as String?,
      email: map['email'] as String?,
      birthDate: _toDate(map['birthDate']),
      gender: map['gender'] as String?,
      weightKg: _toDouble(map['weightKg']),
      heightCm: _toDouble(map['heightCm']),
      // onboardingCompleted, createdAt, updatedAt are set in service,
      // because they are top-level fields in the user document.
    );
  }

  /// Converts profile fields to a map stored under "profile" in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'birthDate': birthDate != null ? Timestamp.fromDate(birthDate!) : null,
      'gender': gender,
      'weightKg': weightKg,
      'heightCm': heightCm,
    }..removeWhere((key, value) => value == null);
  }
}
