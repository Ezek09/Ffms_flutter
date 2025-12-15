import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/task_provider.dart';
import '../models/task_model.dart';

class WorkerTaskScreen extends StatefulWidget {
  final int pondId;
  final int workerId;
  final String token;

  const WorkerTaskScreen({
    super.key,
    required this.pondId,
    required this.workerId,
    required this.token,
  });

  @override
  State<WorkerTaskScreen> createState() => _WorkerTaskScreenState();
}

class _WorkerTaskScreenState extends State<WorkerTaskScreen> {
  late TaskProvider taskProvider;

  @override
  void initState() {
    super.initState();
    taskProvider = Provider.of<TaskProvider>(context, listen: false);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    await taskProvider.fetchTasks(widget.pondId, widget.workerId, widget.token);
  }

  Future<void> _markCompleted(TaskModel task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Task'),
        content: Text('Mark "${task.title}" as completed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Complete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await taskProvider.markCompleted(task.id, widget.token);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Task completed successfully'
                  : 'Failed to complete task',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  Color _getTaskTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'feeding':
        return Colors.orange;
      case 'medication':
        return Colors.red;
      case 'maintenance':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getTaskTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'feeding':
        return Icons.restaurant;
      case 'medication':
        return Icons.medication;
      case 'maintenance':
        return Icons.build;
      default:
        return Icons.task;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: taskProvider,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pond Tasks'),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTasks),
          ],
        ),
        body: Consumer<TaskProvider>(
          builder: (context, provider, _) {
            if (provider.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.error != null) return _buildError(provider.error!);
            if (provider.tasks.isEmpty) return _buildEmpty();

            final pendingTasks = provider.tasks
                .where((t) => t.status.toLowerCase() != 'completed')
                .toList();
            final completedTasks = provider.tasks
                .where((t) => t.status.toLowerCase() == 'completed')
                .toList();

            return RefreshIndicator(
              onRefresh: _loadTasks,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (pendingTasks.isNotEmpty) ...[
                    _buildSectionHeader(
                      'Pending Tasks',
                      pendingTasks.length,
                      Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    ...pendingTasks.map((task) => _buildTaskCard(task)),
                    const SizedBox(height: 24),
                  ],
                  if (completedTasks.isNotEmpty) ...[
                    _buildSectionHeader(
                      'Completed Tasks',
                      completedTasks.length,
                      Colors.green,
                    ),
                    const SizedBox(height: 12),
                    ...completedTasks.map((task) => _buildTaskCard(task)),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count, Color color) {
    return Row(
      children: [
        Container(width: 4, height: 24, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard(TaskModel task) {
    final isCompleted = task.status.toLowerCase() == 'completed';
    final color = _getTaskTypeColor(task.type);
    final icon = _getTaskTypeIcon(task.type);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: isCompleted ? null : () => _markCompleted(task),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (task.remarks.isNotEmpty)
                      Text(
                        task.remarks,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isCompleted ? Icons.check_circle : Icons.check_circle_outline,
                  color: isCompleted ? Colors.green : Colors.grey,
                ),
                onPressed: isCompleted ? null : () => _markCompleted(task),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, color: Colors.red[300], size: 64),
          const SizedBox(height: 16),
          Text(
            'Error loading tasks',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _loadTasks,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.task_alt, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No tasks found',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 4),
          Text(
            'All tasks are completed!',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
