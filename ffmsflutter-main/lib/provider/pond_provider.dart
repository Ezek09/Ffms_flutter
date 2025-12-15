import 'package:flutter/material.dart';
import '../api_services/api_service.dart';
import '../models/pond_model.dart';

class PondProvider extends ChangeNotifier {
  final ApiService apiService;
  PondProvider({required this.apiService});

  List<PondModel> _ponds = [];
  bool _loading = false;
  String? _error;

  List<PondModel> get ponds => _ponds;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchWorkerPonds(int workerId, String token) async {
    _loading = true;
    notifyListeners();
    try {
      _ponds = await apiService
          .getAssignedPonds(workerId, token)
          .then((assignments) => assignments.map((a) => a.pond).toList());
      _error = null;
    } catch (e) {
      _ponds = [];
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
