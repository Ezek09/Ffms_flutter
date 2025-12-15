class FishStock {
  final int id;
  final String species;
  final int quantity;
  final int effectiveQuantity;
  final DateTime actionDate;

  FishStock({
    required this.id,
    required this.species,
    required this.quantity,
    required this.effectiveQuantity,
    required this.actionDate,
  });

  factory FishStock.fromJson(Map<String, dynamic> json) {
    return FishStock(
      id: json['id'],
      species: json['species'],
      quantity: json['quantity'],
      effectiveQuantity: json['effective_quantity'],
      actionDate: DateTime.parse(json['action_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'species': species,
      'quantity': quantity,
      'effective_quantity': effectiveQuantity,
      'action_date': actionDate.toIso8601String(),
    };
  }
}
