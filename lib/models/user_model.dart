class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String? avatar;
  final String role;
  final String status;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatar,
    required this.role,
    required this.status,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    phone: json['phone'],
    avatar: json['avatar'],
    role: json['role'] ?? 'user',
    status: json['status'] ?? 'active',
  );
}
