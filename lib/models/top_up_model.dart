class TopUpModel {
  final int id;
  final int userId;
  final int walletId;
  final double amount;
  final String paymentMethod;
  final String status;
  final DateTime? expiredAt;

  TopUpModel({
    required this.id,
    required this.userId,
    required this.walletId,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    this.expiredAt,
  });

  factory TopUpModel.fromJson(Map<String, dynamic> json) => TopUpModel(
    id: json['id'],
    userId: json['user_id'],
    walletId: json['wallet_id'],
    amount: double.parse(json['amount'].toString()),
    paymentMethod: json['payment_method'],
    status: json['status'],
    expiredAt: json['expired_at'] != null
        ? DateTime.parse(json['expired_at'])
        : null,
  );
}
