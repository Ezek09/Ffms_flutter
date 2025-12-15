import 'package:flutter/material.dart';
import '../api_services/api_service.dart';
import '../models/water_param_model.dart';

class WaterProvider extends ChangeNotifier {
  final ApiService apiService;

  WaterProvider({required this.apiService});

  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;

  List<WaterParameter> _parameters = [];
  List<WaterParameter> get parameters => _parameters;

  Future<void> fetchParameters(int pondId, String token) async {
    _loading = true;
    notifyListeners();
    try {
      _parameters = await apiService.getWaterParameters(pondId, token);
      _error = null;
    } catch (e) {
      _parameters = [];
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addParameter(WaterParameter param, String token) async {
    _loading = true;
    notifyListeners();

    try {
      final success = await apiService.addWaterParameter(param, token);
      _error = null;
      if (success) await fetchParameters(param.pondId, token); // refresh list
      return success;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
