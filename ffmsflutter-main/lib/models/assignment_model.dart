// lib/models/assignment_model.dart
import 'pond_model.dart';

class AssignmentModel {
  final int id;
  final int userId;
  final int pondId;
  final int? netId;
  final PondModel pond;
  final DateTime assignedAt;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  AssignmentModel({
    required this.id,
    required this.userId,
    required this.pondId,
    this.netId,
    required this.pond,
    required this.assignedAt,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    try {
      return AssignmentModel(
        id: _parseInt(json['id']),
        userId: _parseInt(json['user_id']),
        pondId: _parseInt(json['pond_id']),
        netId: json['net_id'] != null ? _parseInt(json['net_id']) : null,
        // if pond is null or not a map, pass empty map so PondModel handles defaults
        pond: PondModel.fromJson(
          json['pond'] is Map ? json['pond'] as Map<String, dynamic> : {},
        ),
        // use assigned_at if provided, otherwise created_at, otherwise now (safe)
        assignedAt: _parseDateTime(json['assigned_at'] ?? json['created_at']),
        createdAt: json['created_at']?.toString(),
        updatedAt: json['updated_at']?.toString(),
        deletedAt: json['deleted_at']?.toString(),
      );
    } catch (e, stackTrace) {
      // keep logging but do not crash parsing of list
      print('❌ Error parsing AssignmentModel: $e');
      print('❌ JSON: $json');
      print('❌ Stack: $stackTrace');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'pond_id': pondId,
      'net_id': netId,
      'pond': pond.toJson(),
      'created_at': createdAt,
      'updated_at': updatedAt,
      'deleted_at': deletedAt,
    };
  }

  String get createdAtFormatted {
    return "${assignedAt.month}/${assignedAt.day}/${assignedAt.year}";
  }

  // Safe parsers
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        // try common formats or fallback
        try {
          return DateTime.parse("${value}Z");
        } catch (_) {
          return DateTime.now();
        }
      }
    }
    return DateTime.now();
  }
}
