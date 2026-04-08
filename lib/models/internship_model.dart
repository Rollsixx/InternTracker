import 'package:cloud_firestore/cloud_firestore.dart';

class ContactModel {
  final String id;
  final String name;
  final String? role;
  final String? email;
  final String? phone;

  ContactModel({
    required this.id,
    required this.name,
    this.role,
    this.email,
    this.phone,
  });

  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      role: map['role'],
      email: map['email'],
      phone: map['phone'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'email': email,
      'phone': phone,
    };
  }

  ContactModel copyWith({
    String? id,
    String? name,
    String? role,
    String? email,
    String? phone,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}

class InternshipModel {
  final String id;
  final String userId;
  final String company;
  final String role;
  final String? location;
  final String status;
  final DateTime? dateApplied;
  final DateTime? deadline;
  final String? url;
  final String notes;
  final List<ContactModel> contacts;
  final DateTime createdAt;
  final DateTime updatedAt;

  InternshipModel({
    required this.id,
    required this.userId,
    required this.company,
    required this.role,
    this.location,
    required this.status,
    this.dateApplied,
    this.deadline,
    this.url,
    this.notes = '',
    this.contacts = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory InternshipModel.fromMap(Map<String, dynamic> map) {
    return InternshipModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      company: map['company'] ?? '',
      role: map['role'] ?? '',
      location: map['location'],
      status: map['status'] ?? 'wishlist',
      dateApplied: map['dateApplied'] != null
          ? (map['dateApplied'] as Timestamp).toDate()
          : null,
      deadline: map['deadline'] != null
          ? (map['deadline'] as Timestamp).toDate()
          : null,
      url: map['url'],
      notes: map['notes'] ?? '',
      contacts:
          (map['contacts'] as List<dynamic>?)
              ?.map((c) => ContactModel.fromMap(c as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'company': company,
      'role': role,
      'location': location,
      'status': status,
      'dateApplied': dateApplied != null
          ? Timestamp.fromDate(dateApplied!)
          : null,
      'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
      'url': url,
      'notes': notes,
      'contacts': contacts.map((c) => c.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  InternshipModel copyWith({
    String? id,
    String? userId,
    String? company,
    String? role,
    String? location,
    String? status,
    DateTime? dateApplied,
    DateTime? deadline,
    String? url,
    String? notes,
    List<ContactModel>? contacts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InternshipModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      company: company ?? this.company,
      role: role ?? this.role,
      location: location ?? this.location,
      status: status ?? this.status,
      dateApplied: dateApplied ?? this.dateApplied,
      deadline: deadline ?? this.deadline,
      url: url ?? this.url,
      notes: notes ?? this.notes,
      contacts: contacts ?? this.contacts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
