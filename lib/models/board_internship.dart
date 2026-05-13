import 'package:cloud_firestore/cloud_firestore.dart';
import 'expertise_category.dart';

class BoardInternship {
  final String id;
  final String role;
  final String company;
  final String? location;
  final String? description;
  final String? requirements;
  final String? salary;
  final String? url;
  final String status; // active, closed
  final String addedBy; // admin uid
  final String? expertiseCategory;
  final DateTime createdAt;
  final DateTime? updatedAt;

  BoardInternship({
    required this.id,
    required this.role,
    required this.company,
    this.location,
    this.description,
    this.requirements,
    this.salary,
    this.url,
    required this.status,
    required this.addedBy,
    this.expertiseCategory,
    required this.createdAt,
    this.updatedAt,
  });

  ExpertiseCategory? get parsedExpertise =>
      ExpertiseCategory.fromString(expertiseCategory);

  factory BoardInternship.fromMap(Map<String, dynamic> map) {
    return BoardInternship(
      id: map['id'] ?? '',
      role: map['role'] ?? '',
      company: map['company'] ?? '',
      location: map['location'],
      description: map['description'],
      requirements: map['requirements'],
      salary: map['salary'],
      url: map['url'],
      status: map['status'] ?? 'active',
      addedBy: map['addedBy'] ?? '',
      expertiseCategory: map['expertiseCategory'],
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'role': role,
      'company': company,
      'location': location,
      'description': description,
      'requirements': requirements,
      'salary': salary,
      'url': url,
      'status': status,
      'addedBy': addedBy,
      'expertiseCategory': expertiseCategory,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  BoardInternship copyWith({
    String? id,
    String? role,
    String? company,
    String? location,
    String? description,
    String? requirements,
    String? salary,
    String? url,
    String? status,
    String? addedBy,
    String? expertiseCategory,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BoardInternship(
      id: id ?? this.id,
      role: role ?? this.role,
      company: company ?? this.company,
      location: location ?? this.location,
      description: description ?? this.description,
      requirements: requirements ?? this.requirements,
      salary: salary ?? this.salary,
      url: url ?? this.url,
      status: status ?? this.status,
      addedBy: addedBy ?? this.addedBy,
      expertiseCategory: expertiseCategory ?? this.expertiseCategory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isActive => status == 'active';
}
