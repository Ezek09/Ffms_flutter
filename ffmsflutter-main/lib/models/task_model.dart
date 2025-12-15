// lib/models/task_model.dart
class TaskModel {
  final int id; // pond_task id
  final int taskId; // task id
  final int pondId; // pond id
  final String title;
  final String remarks;
  final String type;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TaskModel({
    required this.id,
    required this.taskId,
    required this.pondId,
    required this.title,
    required this.remarks,
    required this.type,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: _parseInt(json['id']),
      taskId: _parseInt(json['task_id']),
      pondId: _parseInt(json['pond_id']),
      title: _parseString(json['title']),
      remarks: _parseString(json['remarks']),
      type: _parseString(json['type']),
      status: _parseString(json['status']),
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'task_id': taskId,
      'pond_id': pondId,
      'title': title,
      'remarks': remarks,
      'type': type,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Create a copy with updated fields
  TaskModel copyWith({
    int? id,
    int? taskId,
    int? pondId,
    String? title,
    String? remarks,
    String? type,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      pondId: pondId ?? this.pondId,
      title: title ?? this.title,
      remarks: remarks ?? this.remarks,
      type: type ?? this.type,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static String _parseString(dynamic v) {
    if (v == null) return '';
    return v.toString();
  }

  static DateTime? _parseDateTime(dynamic v) {
    if (v == null) return null;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }
}
