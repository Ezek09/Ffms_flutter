// SAMPLE: pond_supply_model.dart
// I-adjust mo based sa actual structure ng model mo

class PondSupply {
  final int? id;
  final int? workerId;
  final int? pondId;
  final String? pondName;
  final String? item;
  final double quantity;
  final double unitPrice;
  final String? status;

  PondSupply({
    this.id,
    this.workerId,
    this.pondId,
    this.pondName,
    this.item,
    required this.quantity,
    required this.unitPrice,
    this.status,
  });

  factory PondSupply.fromJson(Map<String, dynamic> json) {
    return PondSupply(
      id: json['id'] as int?,
      workerId: json['worker_id'] as int?,
      pondId: json['pond_id'] as int?,
      // Handle nested pond object
      pondName: json['pond'] != null
          ? json['pond']['name'] as String?
          : json['pond_name'] as String?,
      item: json['item'] as String?,
      // Parse quantity - handle both String and num
      quantity: _parseDouble(json['quantity']),
      // Parse unit_price - handle both String and num
      unitPrice: _parseDouble(json['unit_price']),
      status: json['status'] as String? ?? 'pending',
    );
  }

  // Helper to safely parse double from String or num
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'worker_id': workerId,
      'pond_id': pondId,
      'pond_name': pondName,
      'item': item,
      'quantity': quantity,
      'unit_price': unitPrice,
      'status': status,
    };
  }
}
