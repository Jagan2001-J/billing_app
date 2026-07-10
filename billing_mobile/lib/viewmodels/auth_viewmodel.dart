import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/constants.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository authRepository;

  bool _isLoading = false;
  String? _errorMessage;
  String? _token;
  String? _username;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get token => _token;
  String? get username => _username;
  bool get isAuthenticated => _token != null;

  AuthViewModel(this.authRepository) {
    _loadSession();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  // Load existing session on app startup
  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppConstants.keyToken);
    _username = prefs.getString(AppConstants.keyUsername);
    if (_token != null) {
      // Validate token in background
      try {
        final data = await authRepository.getMe();
        _username = data['username'];
        prefs.setString(AppConstants.keyUsername, _username!);
      } catch (e) {
        // Token has expired or server unreachable
        logout();
      }
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password, bool rememberMe) async {
    _setLoading(true);
    _setError(null);
    try {
      final data = await authRepository.login(username, password);
      _token = data['token'];
      _username = data['username'];

      final prefs = await SharedPreferences.getInstance();
      if (rememberMe) {
        await prefs.setString(AppConstants.keyToken, _token!);
        await prefs.setString(AppConstants.keyUsername, _username!);
      } else {
        // Keep in memory, delete stored tokens
        await prefs.remove(AppConstants.keyToken);
        await prefs.remove(AppConstants.keyUsername);
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Login failed. Please check your credentials.');
      return false;
    }
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    _setLoading(true);
    _setError(null);
    try {
      await authRepository.changePassword(oldPassword, newPassword);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to change password. Verify your old password.');
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _username = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyUsername);
    notifyListeners();
  }
}
