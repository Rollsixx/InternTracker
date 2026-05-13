import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  UserRole _role = UserRole.student;
  Map<String, dynamic>? _userData;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  UserRole get role => _role;
  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _role == UserRole.admin;
  bool get isStudent => _role == UserRole.student;

  AuthProvider() {
    _authService.authStateChanges.listen((user) async {
      _user = user;
      if (user != null) {
        _role = await _authService.getUserRole(user.uid);
        _userData = await _authService.getUserData(user.uid);
      } else {
        _role = UserRole.student;
        _userData = null;
      }
      notifyListeners();
    });
  }

  Future<void> refreshUserData() async {
    if (_user != null) {
      _role = await _authService.getUserRole(_user!.uid);
      _userData = await _authService.getUserData(_user!.uid);
      notifyListeners();
    }
  }

  Future<bool> register(
    String email,
    String password,
    String displayName, {
    UserRole role = UserRole.student,
    String? expertise,
    List<String> skills = const [],
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authService.register(
        email,
        password,
        displayName,
        role: role,
        expertise: expertise,
        skills: skills,
      );
      _user = user;
      _role = role;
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

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authService.login(email, password);
      _user = user;
      if (user != null) {
        _role = await _authService.getUserRole(user.uid);
        _userData = await _authService.getUserData(user.uid);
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

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    _user = null;
    _role = UserRole.student;
    _userData = null;
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
