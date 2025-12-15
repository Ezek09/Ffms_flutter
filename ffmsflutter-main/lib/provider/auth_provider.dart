// lib/provider/auth_provider.dart
import 'package:flutter/material.dart';
import '../api_services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService apiService;

  AuthProvider({required this.apiService});

  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _user;
  String? _token;

  bool get loading => _loading;
  String? get errorMessage => _error;
  Map<String, dynamic>? get user => _user;
  String? get token => _token;

  String getInitialRoute() {
    return _user != null && _token != null ? '/dashboard' : '/login';
  }

  Future<bool> login(String username, String password) async {
    _loading = true;
    notifyListeners();
    try {
      final res = await apiService.login(username, password);
      _user = res['user'];
      _token = res['token']?.toString();
      _error = null;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> data) async {
    _loading = true;
    notifyListeners();
    try {
      final res = await apiService.register(data);
      _user = res['user'];
      _token = res['token']?.toString();
      _error = null;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }
}
