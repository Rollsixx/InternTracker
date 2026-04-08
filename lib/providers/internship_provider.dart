import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/internship_model.dart';
import '../services/internship_service.dart';
import '../services/notification_service.dart';

class InternshipProvider extends ChangeNotifier {
  final InternshipService _internshipService = InternshipService();
  final NotificationService _notificationService = NotificationService();
  final Uuid _uuid = const Uuid();

  List<InternshipModel> _internships = [];
  List<InternshipModel> _deadlineInternships = [];
  Map<String, int> _statusCounts = {'total': 0};
  bool _isLoading = false;
  String? _error;
  String? _currentFilter;
  bool _isInitialized = false;
  String? _currentUserId;

  StreamSubscription<List<InternshipModel>>? _internshipsSubscription;
  StreamSubscription<List<InternshipModel>>? _deadlinesSubscription;

  List<InternshipModel> get internships => _internships;
  List<InternshipModel> get deadlineInternships => _deadlineInternships;
  Map<String, int> get statusCounts => _statusCounts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get currentFilter => _currentFilter;

  void initialize(String userId) {
    if (_isInitialized && _currentUserId == userId) return;

    _cancelSubscriptions();
    _currentUserId = userId;
    _isInitialized = true;

    _internshipsSubscription = _internshipService.getInternships(userId).listen(
      (internships) {
        _internships = internships;
        _calculateStatusCounts();
        notifyListeners();
      },
    );

    _deadlinesSubscription = _internshipService
        .getInternshipsWithDeadlines(userId)
        .listen((internships) {
          _deadlineInternships = internships;
          notifyListeners();
        });
  }

  void _cancelSubscriptions() {
    _internshipsSubscription?.cancel();
    _deadlinesSubscription?.cancel();
    _internshipsSubscription = null;
    _deadlinesSubscription = null;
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
