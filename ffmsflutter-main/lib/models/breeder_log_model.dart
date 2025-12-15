// lib/models/breeder_log_model.dart
class BreederLog {
  final int id;
  final int pondId;
  final String species;
  final int maleQuantity;
  final int femaleQuantity;
  final String actionType;
  final String actionDate;
  final String? remarks;

  BreederLog({
    required this.id,
    required this.pondId,
    required this.species,
    required this.maleQuantity,
    required this.femaleQuantity,
    required this.actionType,
    required this.actionDate,
    this.remarks,
  });

  factory BreederLog.fromJson(Map<String, dynamic> json) {
    return BreederLog(
      id: _parseInt(json['id']),
      pondId: _parseInt(json['pond_id']),
      species: _parseString(json['species']),
      maleQuantity: _parseInt(json['male_quantity']),
      femaleQuantity: _parseInt(json['female_quantity']),
      actionType: _parseString(json['action_type']),
      actionDate: _parseString(json['action_date']),
      remarks: json['remarks']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pond_id': pondId,
      'species': species,
      'male_quantity': maleQuantity,
      'female_quantity': femaleQuantity,
      'action_type': actionType,
      'action_date': actionDate,
      'remarks': remarks,
    };
  }

  int get quantity => maleQuantity + femaleQuantity;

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
}
