// lib/provider/breeder_provider.dart
import 'package:flutter/material.dart';
import '../api_services/api_service.dart';
import '../models/breeder_log_model.dart';

class BreederProvider extends ChangeNotifier {
  final ApiService apiService;

  BreederProvider({required this.apiService});

  List<BreederLog> _logs = [];
  bool _loading = false;
  String? _error;

  List<BreederLog> get logs => _logs;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchLogs(int pondId, String token) async {
    _loading = true;
    notifyListeners();
    try {
      _logs = await apiService.fetchBreederLogs(pondId, token);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _logs = [];
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> addLog(BreederLog log, String token) async {
    _loading = true;
    notifyListeners();
    try {
      bool ok = await apiService.addBreederLog(log, token);
      if (ok) {
        _logs.add(log);
      }
    } catch (e) {
      throw Exception("Failed to add log: $e");
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
