class TransactionModel {
  final int id;
  final int userId;
  final int walletId;
  final int productId;
  final String orderId;
  final String phoneNumber;
  final double total;
  final String status;
  final String? createdAt;
  final String? productName;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.walletId,
    required this.productId,
    required this.orderId,
    required this.phoneNumber,
    required this.total,
    required this.status,
    this.createdAt,
    this.productName,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'],
        userId: json['user_id'],
        walletId: json['wallet_id'],
        productId: json['product_id'],
        orderId: json['order_id'],
        phoneNumber: json['phone_number'],
        total: double.parse(json['total'].toString()),
        status: json['status'],
        createdAt: json['created_at'],
        productName: json['product']?['name'],
      );
}
