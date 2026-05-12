import 'package:cloud_firestore/cloud_firestore.dart';

class SavedInternshipService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> saveInternship({
    required String userId,
    required String externalId,
    required String company,
    required String role,
    String? location,
    String? url,
    String? description,
  }) async {
    try {
      final existing = await _firestore
          .collection('saved_internships')
          .where('userId', isEqualTo: userId)
          .where('externalId', isEqualTo: externalId)
          .get();

      if (existing.docs.isNotEmpty) {
        return false;
      }

      await _firestore.collection('saved_internships').add({
        'userId': userId,
        'externalId': externalId,
        'company': company,
        'role': role,
        'location': location,
        'url': url,
        'description': description,
        'savedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeSavedInternship(String userId, String externalId) async {
    try {
      final snapshot = await _firestore
          .collection('saved_internships')
          .where('userId', isEqualTo: userId)
          .where('externalId', isEqualTo: externalId)
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
