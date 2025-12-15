class Transfer {
  final int fromPondId;
  final int toPondId; // This could be a net in case of breeder-to-fingerling
  final int quantity;
  final String transferType;

  Transfer({
    required this.fromPondId,
    required this.toPondId,
    required this.quantity,
    required this.transferType, // "breeder-to-fingerling" or "fingerling-to-growout"
  });

  // Factory method to create Transfer object from JSON
  factory Transfer.fromJson(Map<String, dynamic> json) {
    return Transfer(
      fromPondId: json['from_pond_id'],
      toPondId: json['to_pond_id'],
      quantity: json['quantity'],
      transferType: json['transfer_type'],
    );
  }

  // Convert Transfer object to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'from_pond_id': fromPondId,
      'to_pond_id': toPondId,
      'quantity': quantity,
      'transfer_type': transferType,
    };
  }
}
