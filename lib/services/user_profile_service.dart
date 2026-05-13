import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_profile.dart';

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Stream<UserProfile?> getUserProfileStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromMap(doc.data()!);
      }
      return null;
    });
  }

  Future<bool> updateUserProfile({
    required String uid,
    String? displayName,
    String? course,
    String? yearLevel,
    String? resumeUrl,
    String? phone,
    String? avatarUrl,
    String? expertise,
    List<String>? skills,
  }) async {
    try {
      final updateData = <String, dynamic>{'updatedAt': Timestamp.now()};

      if (displayName != null) updateData['displayName'] = displayName;
      if (course != null) updateData['course'] = course;
      if (yearLevel != null) updateData['yearLevel'] = yearLevel;
      if (resumeUrl != null) updateData['resumeUrl'] = resumeUrl;
      if (phone != null) updateData['phone'] = phone;
      if (avatarUrl != null) updateData['avatarUrl'] = avatarUrl;
      if (expertise != null) updateData['expertise'] = expertise;
      if (skills != null) updateData['skills'] = skills;

      await _firestore.collection('users').doc(uid).update(updateData);
      return true;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return false;
    }
  }

  Future<File?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  Future<String?> uploadProfileImage(String uid, File imageFile) async {
    try {
      final fileName =
          'avatars/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child(fileName);

      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          cacheControl: 'max-age=300',
        ),
      );

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('users').doc(uid).update({
        'avatarUrl': downloadUrl,
        'updatedAt': Timestamp.now(),
      });

      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  Future<void> deleteProfileImage(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'avatarUrl': FieldValue.delete(),
      });
    } catch (e) {
      debugPrint('Error deleting image: $e');
    }
  }

  Future<bool> uploadResume(String uid, File resumeFile) async {
    try {
      final fileName =
          'resumes/$uid/${DateTime.now().millisecondsSinceEpoch}.pdf';
      final ref = _storage.ref().child(fileName);

      final uploadTask = ref.putFile(
        resumeFile,
        SettableMetadata(contentType: 'application/pdf'),
      );

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('users').doc(uid).update({
        'resumeUrl': downloadUrl,
        'updatedAt': Timestamp.now(),
      });

      return true;
    } catch (e) {
      debugPrint('Error uploading resume: $e');
      return false;
    }
  }
}
