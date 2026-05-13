import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

class ExportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> exportInternshipsToCsv() async {
    final snapshot = await _firestore
        .collection('internships')
        .orderBy('createdAt', descending: true)
        .get();

    final buffer = StringBuffer();
    buffer.writeln(
      'Role,Company,Location,Status,Date Applied,Deadline,URL,Notes,User ID,Created At',
    );

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final row = [
        _escapeCsv(data['role'] ?? ''),
        _escapeCsv(data['company'] ?? ''),
        _escapeCsv(data['location'] ?? ''),
        _escapeCsv(data['status'] ?? ''),
        _formatTimestamp(data['dateApplied']),
        _formatTimestamp(data['deadline']),
        _escapeCsv(data['url'] ?? ''),
        _escapeCsv(data['notes'] ?? ''),
        _escapeCsv(data['userId'] ?? ''),
        _formatTimestamp(data['createdAt']),
      ];
      buffer.writeln(row.join(','));
    }

    return _writeToFile(buffer.toString(), 'internships_export.csv');
  }

  Future<String> exportStudentsToCsv() async {
    final snapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'student')
        .orderBy('createdAt', descending: true)
        .get();

    final buffer = StringBuffer();
    buffer.writeln(
      'Name,Email,Course,Year Level,Expertise,Skills,Member Since,Internship Count',
    );

    for (final doc in snapshot.docs) {
      final data = doc.data();

      final internshipsSnapshot = await _firestore
          .collection('internships')
          .where('userId', isEqualTo: data['uid'])
          .get();

      final skills = (data['skills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .join('; ') ??
          '';

      final row = [
        _escapeCsv(data['displayName'] ?? ''),
        _escapeCsv(data['email'] ?? ''),
        _escapeCsv(data['course'] ?? ''),
        _escapeCsv(data['yearLevel'] ?? ''),
        _escapeCsv(data['expertise'] ?? ''),
        _escapeCsv(skills),
        _formatTimestamp(data['createdAt']),
        internshipsSnapshot.docs.length.toString(),
      ];
      buffer.writeln(row.join(','));
    }

    return _writeToFile(buffer.toString(), 'students_export.csv');
  }

  String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
    return timestamp.toString();
  }

  Future<String> _writeToFile(String content, String filename) async {
    try {
      final directory = Directory.systemTemp;
      final file = File('${directory.path}/$filename');
      await file.writeAsString(content);
      return file.path;
    } catch (e) {
      throw Exception('Failed to write CSV file: $e');
    }
  }
}
