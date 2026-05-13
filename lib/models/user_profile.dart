import 'package:cloud_firestore/cloud_firestore.dart';
import 'expertise_category.dart';

class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String role;
  final String? course;
  final String? yearLevel;
  final String? resumeUrl;
  final String? phone;
  final String? avatarUrl;
  final String? expertise;
  final List<String> skills;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.course,
    this.yearLevel,
    this.resumeUrl,
    this.phone,
    this.avatarUrl,
    this.expertise,
    this.skills = const [],
    required this.createdAt,
    this.updatedAt,
  });

  ExpertiseCategory? get expertiseCategory =>
      ExpertiseCategory.fromString(expertise);

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      role: map['role'] ?? 'student',
      course: map['course'],
      yearLevel: map['yearLevel'],
      resumeUrl: map['resumeUrl'],
      phone: map['phone'],
      avatarUrl: map['avatarUrl'],
      expertise: map['expertise'],
      skills: map['skills'] != null
          ? List<String>.from(map['skills'])
          : [],
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : (map['createdAt'] != null
                ? DateTime.parse(map['createdAt'].toString())
                : DateTime.now()),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : (map['updatedAt'] != null
                ? DateTime.parse(map['updatedAt'].toString())
                : null),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'role': role,
      'course': course,
      'yearLevel': yearLevel,
      'resumeUrl': resumeUrl,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'expertise': expertise,
      'skills': skills,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? role,
    String? course,
    String? yearLevel,
    String? resumeUrl,
    String? phone,
    String? avatarUrl,
    String? expertise,
    List<String>? skills,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      course: course ?? this.course,
      yearLevel: yearLevel ?? this.yearLevel,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      expertise: expertise ?? this.expertise,
      skills: skills ?? this.skills,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isStudent => role == 'student';
  bool get hasProfile =>
      course != null || yearLevel != null || resumeUrl != null || phone != null;
  bool get hasExpertise => expertise != null && expertise!.isNotEmpty;
}
