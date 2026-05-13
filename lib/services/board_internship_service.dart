import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/board_internship.dart';

class BoardInternshipService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  Stream<List<BoardInternship>> getActiveInternships() {
    return _firestore
        .collection('board_internships')
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BoardInternship.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<List<BoardInternship>> getAllInternships() {
    return _firestore
        .collection('board_internships')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BoardInternship.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<String> addInternship({
    required String role,
    required String company,
    required String addedBy,
    String? location,
    String? description,
    String? requirements,
    String? salary,
    String? url,
    String? expertiseCategory,
    String status = 'pending',
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();

    await _firestore.collection('board_internships').doc(id).set({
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
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': null,
    });

    return id;
  }

  Future<bool> updateInternship(BoardInternship internship) async {
    try {
      await _firestore
          .collection('board_internships')
          .doc(internship.id)
          .update(internship.copyWith(updatedAt: DateTime.now()).toMap());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteInternship(String id) async {
    try {
      await _firestore.collection('board_internships').doc(id).delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> closeInternship(String id) async {
    try {
      await _firestore.collection('board_internships').doc(id).update({
        'status': 'closed',
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> approveInternship(String id) async {
    try {
      await _firestore.collection('board_internships').doc(id).update({
        'status': 'active',
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> reopenInternship(String id) async {
    try {
      await _firestore.collection('board_internships').doc(id).update({
        'status': 'active',
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<int> getActiveCount() async {
    final snapshot = await _firestore
        .collection('board_internships')
        .where('status', isEqualTo: 'active')
        .get();
    return snapshot.docs.length;
  }
}
