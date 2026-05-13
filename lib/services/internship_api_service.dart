import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/internship_analyzer_service.dart';
import '../utils/constants.dart';

class InternshipApiService {

  final Uuid _uuid = const Uuid();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final InternshipAnalyzerService _analyzer = InternshipAnalyzerService();

  Future<List<Map<String, dynamic>>> fetchInternships({int page = 1}) async {
    try {
      final uri = Uri.parse('${AppConfig.rapidApiBaseUrl}/active-jb-7d');

      final response = await http.get(
        uri,
        headers: {'X-RapidAPI-Key': AppConfig.rapidApiKey, 'X-RapidAPI-Host': AppConfig.rapidApiHost},
      );

      if (response.statusCode == 200) {
        final body = response.body;

        if (body.isNotEmpty && body != '[]') {
          final data = json.decode(body);

          if (data is List) {
            return List<Map<String, dynamic>>.from(data);
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching internships: $e');
    }
    return [];
  }

  Map<String, dynamic>? convertJobToInternship(Map<String, dynamic> job) {
    try {
      String? location;
      if (job['locations_derived'] != null &&
          (job['locations_derived'] as List).isNotEmpty) {
        location = (job['locations_derived'] as List).first.toString();
      } else if (job['locations_raw'] != null &&
          (job['locations_raw'] as List).isNotEmpty) {
        final loc = (job['locations_raw'] as List).first;
        if (loc is Map && loc['address'] != null) {
          final address = loc['address'];
          final parts = <String>[];
          if (address['addressLocality'] != null &&
              address['addressLocality'].toString().isNotEmpty) {
            parts.add(address['addressLocality']);
          }
          if (address['addressRegion'] != null &&
              address['addressRegion'].toString().isNotEmpty) {
            parts.add(address['addressRegion']);
          }
          if (address['addressCountry'] != null &&
              address['addressCountry'].toString().isNotEmpty) {
            parts.add(address['addressCountry']);
          }
          if (parts.isNotEmpty) {
            location = parts.join(', ');
          }
        }
      }

      String? salary;
      if (job['salary'] != null) {
        salary = job['salary'].toString();
      } else if (job['salary_raw'] != null) {
        salary = job['salary_raw'].toString();
      }

      String? employmentType;
      if (job['employment_type'] != null &&
          (job['employment_type'] as List).isNotEmpty) {
        employmentType = (job['employment_type'] as List).first.toString();
      }

      String? description;
      if (job['description'] != null) {
        description = job['description'].toString();
      } else if (job['linkedin_org_description'] != null) {
        description = job['linkedin_org_description'].toString();
      }
      if (description != null && description.length > 500) {
        description = description.substring(0, 500) + '...';
      }

      final title =
          job['title']?.toString() ??
          job['role']?.toString() ??
          job['job_title']?.toString() ??
          'Unknown Position';
      final organization =
          job['organization']?.toString() ??
          job['company']?.toString() ??
          job['employer_name']?.toString() ??
          'Unknown Company';

      if (title.isEmpty ||
          title == 'Unknown Position' ||
          organization.isEmpty ||
          organization == 'Unknown Company') {
        return null;
      }

      return {
        'role': title,
        'company': organization,
        'location': location,
        'description': description,
        'requirements': employmentType != null
            ? 'Employment Type: $employmentType'
            : null,
        'salary': salary,
        'url': job['url']?.toString() ?? job['apply_link']?.toString(),
      };
    } catch (e) {
      return null;
    }
  }

  Future<String?> addJobToBoard(
    Map<String, dynamic> job, {
    String addedBy = 'api',
  }) async {
    final internshipData = convertJobToInternship(job);
    if (internshipData == null) return null;

    final id = _uuid.v4();
    final now = DateTime.now();

    final category = _analyzer.analyze(
      title: internshipData['role'] ?? '',
      description: internshipData['description'],
      requirements: internshipData['requirements'],
    );

    try {
      await _firestore.collection('board_internships').doc(id).set({
        'id': id,
        ...internshipData,
        'status': 'pending',
        'addedBy': addedBy,
        'expertiseCategory': category.jsonValue,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': null,
      });
      return id;
    } catch (e) {
      return null;
    }
  }

  Future<int> addMultipleJobsToBoard(
    List<Map<String, dynamic>> jobs, {
    String addedBy = 'api',
    Function(int, int)? onProgress,
  }) async {
    int added = 0;
    int batchCount = 0;
    WriteBatch? batch;
    const int batchLimit = 500;

    for (int i = 0; i < jobs.length; i++) {
      if (batchCount == 0) {
        batch = _firestore.batch();
      }

      final internshipData = convertJobToInternship(jobs[i]);
      if (internshipData == null) {
        onProgress?.call(i + 1, jobs.length);
        continue;
      }

      final id = _uuid.v4();
      final now = DateTime.now();

      final category = _analyzer.analyze(
        title: internshipData['role'] ?? '',
        description: internshipData['description'],
        requirements: internshipData['requirements'],
      );

      final docRef = _firestore.collection('board_internships').doc(id);
      batch!.set(docRef, {
        'id': id,
        ...internshipData,
        'status': 'pending',
        'addedBy': addedBy,
        'expertiseCategory': category.jsonValue,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': null,
      });

      batchCount++;
      onProgress?.call(i + 1, jobs.length);

      if (batchCount >= batchLimit || i == jobs.length - 1) {
        try {
          await batch!.commit();
          added += batchCount;
        } catch (e) {
          debugPrint('Error committing batch at index $i: $e');
        }
        batchCount = 0;
      }
    }
    return added;
  }
}
