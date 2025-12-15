class UserModel {
  final int id;
  final String fullname;
  final String username;
  final String email;
  final String? phone;
  final String role; // 'admin' or 'worker'
  final String status; // 'pending', 'approved', 'rejected'
  final String? createdAt;
  final String? updatedAt;

  UserModel({
    required this.id,
    required this.fullname,
    required this.username,
    required this.email,
    this.phone,
    required this.role,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: _parseInt(json['id']),
      fullname: json['fullname']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      role: json['role']?.toString() ?? 'worker',
      status: json['status']?.toString() ?? 'pending',
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullname': fullname,
      'username': username,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Helper method to safely parse int
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  // Helper getters
  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isPending => status.toLowerCase() == 'pending';
  bool get isRejected => status.toLowerCase() == 'rejected';
  bool get isWorker => role.toLowerCase() == 'worker';
  bool get isAdmin => role.toLowerCase() == 'admin';
}
