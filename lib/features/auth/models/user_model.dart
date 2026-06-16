class UserModel {
  final int id;
  final String name;
  final String email;
  final String role; // 'admin' or 'customer'
  final String? phone; // Nullable since customers might not have it filled yet

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
  });

  // --- 1. Parse JSON from Laravel API into Dart Object ---
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Guest User',
      email: json['email'] ?? '',
      role: json['role'] ?? 'customer',
      phone: json['phone'], // Stays null if missing from DB
    );
  }

  // --- 2. Convert Dart Object back to JSON (Useful if updating profile data) ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
    };
  }
}
