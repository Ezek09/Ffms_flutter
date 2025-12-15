// lib/provider/assignment_provider.dart
import 'package:flutter/material.dart';
import '../models/assignment_model.dart';
import '../api_services/api_service.dart';

class AssignmentProvider extends ChangeNotifier {
  final ApiService apiService;
  final int workerId;
  final String token;

  AssignmentProvider({
    required this.apiService,
    required this.workerId,
    required this.token,
  });

  List<AssignmentModel> _assignments = [];
  List<AssignmentModel> get assignments => _assignments;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchAssignedPonds({
    required int workerId,
    required String token,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      _assignments = await apiService.getAssignedPonds(workerId, token);
    } catch (e) {
      debugPrint("Error fetching ponds: $e");
      _assignments = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add transfer method
  Future<bool> addTransfer(Map<String, dynamic> transferPayload) async {
    _isLoading = true;
    notifyListeners();
    try {
      final success = await apiService.addTransfer(transferPayload, token);
      return success;
    } catch (e) {
      debugPrint("Error during transfer: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
