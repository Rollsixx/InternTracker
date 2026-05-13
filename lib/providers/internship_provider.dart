import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/internship_model.dart';
import '../models/internship_item.dart';
import '../models/app_notification.dart';
import '../services/internship_service.dart';
import '../services/saved_internship_service.dart';
import '../services/notification_service.dart' as local;
import '../services/notification_center_service.dart';

class InternshipProvider extends ChangeNotifier {
  final InternshipService _internshipService = InternshipService();
  final local.NotificationService _notificationService =
      local.NotificationService();
  final SavedInternshipService _savedService = SavedInternshipService();
  final NotificationCenterService _notificationCenterService =
      NotificationCenterService();
  final Uuid _uuid = const Uuid();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<InternshipModel> _internships = [];
  List<Map<String, dynamic>> _savedInternships = [];
  List<InternshipModel> _deadlineInternships = [];
  Map<String, int> _statusCounts = {'total': 0};
  bool _isLoading = false;
  String? _error;
  String? _currentFilter;
  String? _currentUserId;

  StreamSubscription<List<InternshipModel>>? _internshipsSubscription;
  StreamSubscription<List<InternshipModel>>? _deadlinesSubscription;
  StreamSubscription<QuerySnapshot>? _savedSubscription;

  List<InternshipModel> get internships => _internships;
  List<Map<String, dynamic>> get savedInternships => _savedInternships;
  List<InternshipModel> get deadlineInternships => _deadlineInternships;
  Map<String, int> get statusCounts => _statusCounts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get currentFilter => _currentFilter;

  List<InternshipItem> get allItems {
    final tracked = _internships
        .map((i) => InternshipItem.fromTracked(i))
        .toList();
    final saved = _savedInternships
        .map((i) => InternshipItem.fromSaved(i))
        .toList();
    return [...tracked, ...saved];
  }

  void initialize(String userId) {
    _cancelSubscriptions();
    _clearData();
    _currentUserId = userId;

    _internshipsSubscription = _internshipService.getInternships(userId).listen(
      (internships) {
        _internships = internships;
        _calculateStatusCounts();
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Internship stream error: $e');
        _error = 'Failed to load internships';
        notifyListeners();
      },
    );

    _deadlinesSubscription = _internshipService
        .getInternshipsWithDeadlines(userId)
        .listen((internships) {
          _deadlineInternships = internships;
          notifyListeners();
        }, onError: (e) {
          debugPrint('Deadline stream error: $e');
        });

    _savedSubscription = _firestore
        .collection('saved_internships')
        .where('userId', isEqualTo: userId)
        .orderBy('savedAt', descending: true)
        .snapshots()
        .listen((snapshot) {
          _savedInternships = snapshot.docs.map((doc) => doc.data()).toList();
          notifyListeners();
        }, onError: (e) {
          debugPrint('Saved internships stream error: $e');
        });
  }

  void _cancelSubscriptions() {
    _internshipsSubscription?.cancel();
    _deadlinesSubscription?.cancel();
    _savedSubscription?.cancel();
    _internshipsSubscription = null;
    _deadlinesSubscription = null;
    _savedSubscription = null;
  }

  void _clearData() {
    _internships = [];
    _savedInternships = [];
    _deadlineInternships = [];
    _statusCounts = {'total': 0};
    _currentFilter = null;
  }

  void reset() {
    _cancelSubscriptions();
    _clearData();
    _currentUserId = null;
    _error = null;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_currentUserId != null) {
      final userId = _currentUserId!;
      _cancelSubscriptions();
      _clearData();
      _currentUserId = null;
      await Future.delayed(const Duration(milliseconds: 300));
      initialize(userId);
    }
  }

  void _calculateStatusCounts() {
    final counts = <String, int>{
      'wishlist': 0,
      'applied': 0,
      'interview': 0,
      'offer': 0,
      'rejected': 0,
      'total': _internships.length,
    };

    for (final internship in _internships) {
      counts[internship.status] = (counts[internship.status] ?? 0) + 1;
    }

    _statusCounts = counts;
  }

  void setFilter(String? status) {
    _currentFilter = status;
    notifyListeners();
  }

  List<InternshipModel> get filteredInternships {
    if (_currentFilter == null || _currentFilter!.isEmpty) {
      return _internships;
    }
    return _internships.where((i) => i.status == _currentFilter).toList();
  }

  List<InternshipItem> get filteredItems {
    final all = allItems;
    if (_currentFilter == null || _currentFilter!.isEmpty) {
      return all;
    }
    return all.where((i) => i.status == _currentFilter).toList();
  }

  InternshipModel? get mostRecentApplication {
    if (_internships.isEmpty) return null;
    return _internships.first;
  }

  InternshipModel? get nextDeadline {
    final now = DateTime.now();
    final upcoming = _deadlineInternships
        .where((i) => i.deadline != null && i.deadline!.isAfter(now))
        .toList();
    if (upcoming.isEmpty) return null;
    upcoming.sort((a, b) => a.deadline!.compareTo(b.deadline!));
    return upcoming.first;
  }

  Future<bool> addInternship({
    required String userId,
    required String company,
    required String role,
    String? location,
    required String status,
    DateTime? dateApplied,
    DateTime? deadline,
    String? url,
    String notes = '',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final internship = InternshipModel(
        id: '',
        userId: userId,
        company: company,
        role: role,
        location: location,
        status: status,
        dateApplied: dateApplied,
        deadline: deadline,
        url: url,
        notes: notes,
        contacts: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final id = await _internshipService.addInternship(internship);

      if (deadline != null) {
        final notificationId = _notificationService.generateNotificationId(id);
        await _notificationService.scheduleDeadlineReminder(
          id: notificationId,
          company: company,
          role: role,
          deadline: deadline,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateInternship(InternshipModel internship) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _internshipService.updateInternship(internship);

      if (internship.deadline != null) {
        final notificationId = _notificationService.generateNotificationId(
          internship.id,
        );
        await _notificationService.cancelNotification(notificationId);
        await _notificationService.scheduleDeadlineReminder(
          id: notificationId,
          company: internship.company,
          role: internship.role,
          deadline: internship.deadline!,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteInternship(String internshipId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final notificationId = _notificationService.generateNotificationId(
        internshipId,
      );
      await _notificationService.cancelNotification(notificationId);
      await _internshipService.deleteInternship(internshipId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> saveExternalInternship({
    required String userId,
    required String externalId,
    required String company,
    required String role,
    String? location,
    String? url,
    String? description,
  }) async {
    try {
      return await _savedService.saveInternship(
        userId: userId,
        externalId: externalId,
        company: company,
        role: role,
        location: location,
        url: url,
        description: description,
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeSavedInternship(String userId, String externalId) async {
    try {
      return await _savedService.removeSavedInternship(userId, externalId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  bool isInternshipSaved(String externalId) {
    return _savedInternships.any((s) => s['externalId'] == externalId);
  }

  Future<void> scheduleDeadlineReminder({
    required String internshipId,
    required String company,
    required String role,
    required DateTime deadline,
    String? userId,
  }) async {
    final effectiveUserId = userId ?? _currentUserId;
    if (effectiveUserId == null) return;

    final notificationId = _notificationService.generateNotificationId(
      internshipId,
    );

    await _notificationService.scheduleDeadlineReminder(
      id: notificationId,
      company: company,
      role: role,
      deadline: deadline,
    );

    await _notificationCenterService.addNotification(
      userId: effectiveUserId,
      title: 'Deadline Reminder Set',
      body: 'You\'ll be reminded about $role at $company deadline',
      type: NotificationType.deadlineReminder,
      relatedId: internshipId,
    );
  }

  Future<bool> addContact(
    String internshipId,
    String name,
    String? role,
    String? email,
    String? phone,
  ) async {
    try {
      final contact = ContactModel(
        id: _uuid.v4(),
        name: name,
        role: role,
        email: email,
        phone: phone,
      );

      await _internshipService.addContact(internshipId, contact);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateContact(
    String internshipId,
    String contactId,
    String name,
    String? role,
    String? email,
    String? phone,
  ) async {
    try {
      final contact = ContactModel(
        id: contactId,
        name: name,
        role: role,
        email: email,
        phone: phone,
      );

      await _internshipService.updateContact(internshipId, contact);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteContact(String internshipId, String contactId) async {
    try {
      await _internshipService.deleteContact(internshipId, contactId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}
