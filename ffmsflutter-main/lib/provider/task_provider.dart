// lib/provider/task_provider.dart
import 'package:flutter/material.dart';
import '../api_services/api_service.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final ApiService apiService;

  TaskProvider({required this.apiService});

  List<TaskModel> _tasks = [];
  bool _loading = false;
  String? _error;

  List<TaskModel> get tasks => _tasks;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchTasks(int pondId, int workerId, String token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await apiService.getPondTasks(pondId, workerId, token);
      _error = null;
      print('✅ Loaded ${_tasks.length} tasks');
    } catch (e) {
      _error = e.toString();
      _tasks = [];
      print('❌ Error loading tasks: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> markCompleted(int pondTaskId, String token) async {
    try {
      print('📤 Attempting to complete task ID: $pondTaskId');

      final success = await apiService.markTaskCompleted(pondTaskId, token);

      if (success) {
        // Update the task status locally
        final index = _tasks.indexWhere((t) => t.id == pondTaskId);
        if (index != -1) {
          _tasks[index] = _tasks[index].copyWith(
            status: 'completed',
            updatedAt: DateTime.now(),
          );
          print('✅ Task $pondTaskId marked as completed');
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _error = e.toString();
      print('❌ Error completing task: $e');
      notifyListeners();
      return false;
    }
  }
}
