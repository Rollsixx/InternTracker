import 'package:flutter/material.dart';

enum ExpertiseCategory {
  softwareDevelopment,
  dataScience,
  cybersecurity,
  networkAdmin,
  databaseAdmin,
  itSupport,
  uiUxDesign,
  qaTesting,
  cloudDevOps,
  systemsAdmin,
  technicalWriting,
  itProjectManagement;

  String get displayName {
    switch (this) {
      case ExpertiseCategory.softwareDevelopment:
        return 'Software Development';
      case ExpertiseCategory.dataScience:
        return 'Data Science / ML';
      case ExpertiseCategory.cybersecurity:
        return 'Cybersecurity';
      case ExpertiseCategory.networkAdmin:
        return 'Network Administration';
      case ExpertiseCategory.databaseAdmin:
        return 'Database Administration';
      case ExpertiseCategory.itSupport:
        return 'IT Support / Helpdesk';
      case ExpertiseCategory.uiUxDesign:
        return 'UI/UX Design';
      case ExpertiseCategory.qaTesting:
        return 'QA / Testing';
      case ExpertiseCategory.cloudDevOps:
        return 'Cloud / DevOps';
      case ExpertiseCategory.systemsAdmin:
        return 'Systems Administration';
      case ExpertiseCategory.technicalWriting:
        return 'Technical Writing';
      case ExpertiseCategory.itProjectManagement:
        return 'IT Project Management';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpertiseCategory.softwareDevelopment:
        return Icons.code;
      case ExpertiseCategory.dataScience:
        return Icons.analytics;
      case ExpertiseCategory.cybersecurity:
        return Icons.shield;
      case ExpertiseCategory.networkAdmin:
        return Icons.hub;
      case ExpertiseCategory.databaseAdmin:
        return Icons.storage;
      case ExpertiseCategory.itSupport:
        return Icons.support_agent;
      case ExpertiseCategory.uiUxDesign:
        return Icons.palette;
      case ExpertiseCategory.qaTesting:
        return Icons.bug_report;
      case ExpertiseCategory.cloudDevOps:
        return Icons.cloud;
      case ExpertiseCategory.systemsAdmin:
        return Icons.computer;
      case ExpertiseCategory.technicalWriting:
        return Icons.article;
      case ExpertiseCategory.itProjectManagement:
        return Icons.assignment;
    }
  }

  static const List<ExpertiseCategory> all = [
    ExpertiseCategory.softwareDevelopment,
    ExpertiseCategory.dataScience,
    ExpertiseCategory.cybersecurity,
    ExpertiseCategory.networkAdmin,
    ExpertiseCategory.databaseAdmin,
    ExpertiseCategory.itSupport,
    ExpertiseCategory.uiUxDesign,
    ExpertiseCategory.qaTesting,
    ExpertiseCategory.cloudDevOps,
    ExpertiseCategory.systemsAdmin,
    ExpertiseCategory.technicalWriting,
    ExpertiseCategory.itProjectManagement,
  ];

  static ExpertiseCategory? fromString(String? value) {
    if (value == null) return null;
    return ExpertiseCategory.all.firstWhere(
      (e) => e.name == value,
      orElse: () => ExpertiseCategory.softwareDevelopment,
    );
  }

  String get jsonValue => name;
}
