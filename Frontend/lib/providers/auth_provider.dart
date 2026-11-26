import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

enum AuthState { uninitialized, authenticated, authenticating, unauthenticated, error }

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  AuthState _status = AuthState.uninitialized;
  User? _user;
  String? _errorMessage;

  AuthProvider() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  AuthState get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AuthState.authenticating;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _onAuthStateChanged(User? user) async {
    if (user == null) {
      _status = AuthState.unauthenticated;
      _user = null;
    } else {
      _user = user;
      _status = AuthState.authenticated;
    }
    notifyListeners();
  }

  // Register user
  Future<bool> signUp(String email, String password) async {
    _status = AuthState.authenticating;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.signUp(email, password);
      return true;
    } catch (e) {
      _status = AuthState.unauthenticated;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Login user
  Future<bool> login(String email, String password) async {
    _status = AuthState.authenticating;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.login(email, password);
      return true;
    } catch (e) {
      _status = AuthState.unauthenticated;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Logout user
  Future<void> logout() async {
    await _authService.logout();
    _status = AuthState.unauthenticated;
    _user = null;
    notifyListeners();
  }
}
