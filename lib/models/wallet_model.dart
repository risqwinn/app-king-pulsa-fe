class WalletModel {
  final int id;
  final int userId;
  final double balance;
  final UserWallet? user;

  WalletModel({
    required this.id,
    required this.userId,
    required this.balance,
    this.user,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) => WalletModel(
    id: json['id'],
    userId: json['user_id'],
    balance: double.parse(json['balance'].toString()),
    user: json['user'] != null ? UserWallet.fromJson(json['user']) : null,
  );
}

class UserWallet {
  final String name;
  final String email;
  final String phone;

  UserWallet({required this.name, required this.email, required this.phone});

  factory UserWallet.fromJson(Map<String, dynamic> json) => UserWallet(
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
  );
}
