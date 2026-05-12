import '../models/internship_model.dart';

enum InternshipItemType { tracked, saved }

class InternshipItem {
  final String id;
  final String company;
  final String role;
  final String? location;
  final String status;
  final DateTime? dateApplied;
  final DateTime? deadline;
  final String? url;
  final String notes;
  final DateTime createdAt;
  final InternshipItemType type;
  final String? externalId;

  InternshipItem({
    required this.id,
    required this.company,
    required this.role,
    this.location,
    required this.status,
    this.dateApplied,
    this.deadline,
    this.url,
    this.notes = '',
    required this.createdAt,
    required this.type,
    this.externalId,
  });

  factory InternshipItem.fromTracked(InternshipModel model) {
    return InternshipItem(
      id: model.id,
      company: model.company,
      role: model.role,
      location: model.location,
      status: model.status,
      dateApplied: model.dateApplied,
      deadline: model.deadline,
      url: model.url,
      notes: model.notes,
      createdAt: model.createdAt,
      type: InternshipItemType.tracked,
    );
  }

  factory InternshipItem.fromSaved(Map<String, dynamic> data) {
    return InternshipItem(
      id: data['id'] ?? '',
      company: data['company'] ?? '',
      role: data['role'] ?? '',
      location: data['location'],
      status: data['status'] ?? 'saved',
      dateApplied: data['savedAt']?.toDate(),
      deadline: null,
      url: data['url'],
      notes: data['description'] ?? '',
      createdAt: data['savedAt']?.toDate() ?? DateTime.now(),
      type: InternshipItemType.saved,
      externalId: data['externalId'],
    );
  }

  bool get isSaved => type == InternshipItemType.saved;
  bool get isTracked => type == InternshipItemType.tracked;
}
