// lib/models/pond_model.dart
class PondModel {
  final int id;
  final String name;
  final String type;
  final String category;
  final String? location;
  final double sqm;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  PondModel({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    this.location,
    required this.sqm,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory PondModel.fromJson(Map<String, dynamic> json) {
    try {
      return PondModel(
        id: _parseInt(json['id']),
        name: _parseString(json['name'] ?? json['pond_name']),
        type: _parseString(json['type'] ?? json['type_class']),
        category: _parseString(json['category']),
        location: json['location']?.toString(),
        sqm: _parseDouble(json['sqm']),
        createdAt: json['created_at']?.toString(),
        updatedAt: json['updated_at']?.toString(),
        deletedAt: json['deleted_at']?.toString(),
      );
    } catch (e, st) {
      print('❌ Error parsing PondModel: $e\n$json\n$st');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'category': category,
      'location': location,
      'sqm': sqm,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'deleted_at': deletedAt,
    };
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
