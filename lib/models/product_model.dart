class ProductModel {
  final int id;
  final int operatorId;
  final int categoryId;
  final String name;
  final String code;
  final double price;
  final double sellingPrice;
  final bool isActive;

  ProductModel({
    required this.id,
    required this.operatorId,
    required this.categoryId,
    required this.name,
    required this.code,
    required this.price,
    required this.sellingPrice,
    required this.isActive,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'],
    operatorId: json['operator_id'],
    categoryId: json['category_id'],
    name: json['name'],
    code: json['code'],
    price: double.parse(json['price'].toString()),
    sellingPrice: double.parse(json['selling_price'].toString()),
    isActive: json['is_active'] == true || json['is_active'] == 1,
  );
}
