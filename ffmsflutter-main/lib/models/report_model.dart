class Report {
  final int? id;
  final int workerId;
  final int pondId;
  final String reason;
  final String? image;
  final String status;
  final Map<String, dynamic>? pond;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Report({
    this.id,
    required this.workerId,
    required this.pondId,
    required this.reason,
    this.image,
    this.status = 'Pending',
    this.pond,
    this.createdAt,
    this.updatedAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      workerId: json['worker_id'],
      pondId: json['pond_id'],
      reason: json['reason'],
      image: json['image'],
      status: json['status'] ?? 'Pending',
      pond: json['pond'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'worker_id': workerId,
      'pond_id': pondId,
      'reason': reason,
      if (image != null) 'image': image,
      'status': status,
    };
  }
}
