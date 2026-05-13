import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { student, admin }

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data();
  }

  Future<UserRole> getUserRole(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      final role = doc.data()?['role'] as String?;
      return role == 'admin' ? UserRole.admin : UserRole.student;
    }
    return UserRole.student;
  }

  Future<User?> register(
    String email,
    String password,
    String displayName, {
    UserRole role = UserRole.student,
    String? expertise,
    List<String> skills = const [],
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        await credential.user!.updateDisplayName(displayName);

        final userData = <String, dynamic>{
          'uid': credential.user!.uid,
          'email': email,
          'displayName': displayName,
          'role': role == UserRole.admin ? 'admin' : 'student',
          'createdAt': Timestamp.now(),
        };

        if (role == UserRole.student) {
          userData['expertise'] = expertise ?? '';
          userData['skills'] = skills;
        }

        await _firestore.collection('users').doc(credential.user!.uid).set(
          userData,
        );
      }

      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<int> getTotalStudentsCount() async {
    final snapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'student')
        .get();
    return snapshot.docs.length;
  }

  Future<List<Map<String, dynamic>>> getAllStudents() async {
    final snapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'student')
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<Map<String, int>> getStudentStats() async {
    final students = await getAllStudents();
    final internshipsSnapshot = await _firestore
        .collection('internships')
        .get();

    final studentUids = students.map((s) => s['uid'] as String).toSet();
    final activeStudents = <String>{};

    for (final doc in internshipsSnapshot.docs) {
      final userId = doc.data()['userId'] as String?;
      if (userId != null && studentUids.contains(userId)) {
        activeStudents.add(userId);
      }
    }

    return {
      'totalStudents': students.length,
      'activeStudents': activeStudents.length,
      'totalApplications': internshipsSnapshot.docs.length,
    };
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password is too weak';
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password';
      case 'invalid-email':
        return 'Invalid email address';
      default:
        return 'An error occurred. Please try again';
    }
  }
}
