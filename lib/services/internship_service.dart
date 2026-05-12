import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/internship_model.dart';

class InternshipService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  Stream<List<InternshipModel>> getInternships(String userId) {
    return _firestore
        .collection('internships')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => InternshipModel.fromMap(doc.data()))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Stream<List<InternshipModel>> getInternshipsByStatus(
    String userId,
    String status,
  ) {
    return _firestore
        .collection('internships')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => InternshipModel.fromMap(doc.data()))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Stream<List<InternshipModel>> getInternshipsWithDeadlines(String userId) {
    return _firestore
        .collection('internships')
        .where('userId', isEqualTo: userId)
        .where('deadline', isNotEqualTo: null)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => InternshipModel.fromMap(doc.data()))
              .where((i) => i.deadline != null)
              .toList();
          list.sort((a, b) {
            if (a.deadline == null) return 1;
            if (b.deadline == null) return -1;
            return a.deadline!.compareTo(b.deadline!);
          });
          return list;
        });
  }

  Future<InternshipModel?> getInternshipById(String internshipId) async {
    final doc = await _firestore
        .collection('internships')
        .doc(internshipId)
        .get();
    if (doc.exists) {
      return InternshipModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<String> addInternship(InternshipModel internship) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final newInternship = internship.copyWith(
      id: id,
      createdAt: now,
      updatedAt: now,
    );

    await _firestore
        .collection('internships')
        .doc(id)
        .set(newInternship.toMap());
    return id;
  }

  Future<void> updateInternship(InternshipModel internship) async {
    final updatedInternship = internship.copyWith(updatedAt: DateTime.now());
    await _firestore
        .collection('internships')
        .doc(internship.id)
        .update(updatedInternship.toMap());
  }

  Future<void> deleteInternship(String internshipId) async {
    await _firestore.collection('internships').doc(internshipId).delete();
  }

  Future<void> addContact(String internshipId, ContactModel contact) async {
    final doc = await _firestore
        .collection('internships')
        .doc(internshipId)
        .get();
    if (doc.exists) {
      final internship = InternshipModel.fromMap(doc.data()!);
      final updatedContacts = [...internship.contacts, contact];
      await _firestore.collection('internships').doc(internshipId).update({
        'contacts': updatedContacts.map((c) => c.toMap()).toList(),
        'updatedAt': DateTime.now(),
      });
    }
  }

  Future<void> updateContact(String internshipId, ContactModel contact) async {
    final doc = await _firestore
        .collection('internships')
        .doc(internshipId)
        .get();
    if (doc.exists) {
      final internship = InternshipModel.fromMap(doc.data()!);
      final updatedContacts = internship.contacts.map((c) {
        return c.id == contact.id ? contact : c;
      }).toList();
      await _firestore.collection('internships').doc(internshipId).update({
        'contacts': updatedContacts.map((c) => c.toMap()).toList(),
        'updatedAt': DateTime.now(),
      });
    }
  }

  Future<void> deleteContact(String internshipId, String contactId) async {
    final doc = await _firestore
        .collection('internships')
        .doc(internshipId)
        .get();
    if (doc.exists) {
      final internship = InternshipModel.fromMap(doc.data()!);
      final updatedContacts = internship.contacts
          .where((c) => c.id != contactId)
          .toList();
      await _firestore.collection('internships').doc(internshipId).update({
        'contacts': updatedContacts.map((c) => c.toMap()).toList(),
        'updatedAt': DateTime.now(),
      });
    }
  }

  Future<Map<String, int>> getStatusCounts(String userId) async {
    final snapshot = await _firestore
        .collection('internships')
        .where('userId', isEqualTo: userId)
        .get();

    final counts = <String, int>{
      'wishlist': 0,
      'applied': 0,
      'interview': 0,
      'offer': 0,
      'rejected': 0,
      'total': snapshot.docs.length,
    };

    for (final doc in snapshot.docs) {
      final status = doc.data()['status'] as String;
      counts[status] = (counts[status] ?? 0) + 1;
    }

    return counts;
  }
}
