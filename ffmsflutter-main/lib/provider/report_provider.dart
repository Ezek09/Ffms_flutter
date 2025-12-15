import 'package:flutter/material.dart';
import '../api_services/api_service.dart';
import '../models/report_model.dart';

class ReportProvider extends ChangeNotifier {
  final ApiService apiService;
  List<Report> reports = [];
  bool isLoading = false;
  String errorMessage = '';

  ReportProvider({required this.apiService});

  // Fetch reports for a specific worker
  Future<void> fetchReports({
    required String token,
    required int workerId,
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      final response = await apiService.fetchReports(token);

      if (response != null && response['data'] != null) {
        final allReports = (response['data'] as List)
            .map((json) => Report.fromJson(json))
            .toList();

        reports = allReports.where((r) => r.workerId == workerId).toList();
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Submit a new report
  Future<bool> submitReport(Report report, String token) async {
    try {
      final success = await apiService.submitReport(report.toJson(), token);
      if (success) {
        reports.add(report);
        notifyListeners();
      }
      return success;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
