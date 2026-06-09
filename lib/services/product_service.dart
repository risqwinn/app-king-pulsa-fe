import 'package:king_pulsa/models/product_model.dart';
import 'package:king_pulsa/services/api_client.dart';

class ProductService {
  // User
  static Future<List<ProductModel>> getProducts({
    int? operatorId,
    int? categoryId,
  }) async {
    String endpoint = '/auth/product/me';
    final params = <String>[];
    if (operatorId != null) params.add('operator_id=$operatorId');
    if (categoryId != null) params.add('category_id=$categoryId');
    if (params.isNotEmpty) endpoint += '?${params.join('&')}';

    final response = await ApiClient.get(endpoint);
    final List data = response['data'] ?? response;
    return data.map((e) => ProductModel.fromJson(e)).toList();
  }

  // Admin
  static Future<List<ProductModel>> getAllProducts() async {
    final response = await ApiClient.get('/product');
    final List data = response['data'] ?? response;
    return data.map((e) => ProductModel.fromJson(e)).toList();
  }

  // Admin - by ID
  static Future<ProductModel> getProduct(int id) async {
    final response = await ApiClient.get('/product/$id');
    final data = response['data'] ?? response;
    return ProductModel.fromJson(data);
  }

  // Admin
  static Future<ProductModel> createProduct({
    required int operatorId,
    required int categoryId,
    required String name,
    required String code,
    required double price,
    required double sellingPrice,
    required bool isActive,
  }) async {
    final response = await ApiClient.post(
      '/product',
      body: {
        'operator_id': operatorId,
        'category_id': categoryId,
        'name': name,
        'code': code,
        'price': price,
        'selling_price': sellingPrice,
        'is_active': isActive ? 1 : 0,
      },
    );
    final data = response['data'] ?? response;
    return ProductModel.fromJson(data);
  }

  // Admin
  static Future<ProductModel> updateProduct({
    required int id,
    required int operatorId,
    required int categoryId,
    required String name,
    required String code,
    required double price,
    required double sellingPrice,
    required bool isActive,
  }) async {
    final response = await ApiClient.put(
      '/product/$id',
      body: {
        'operator_id': operatorId,
        'category_id': categoryId,
        'name': name,
        'code': code,
        'price': price,
        'selling_price': sellingPrice,
        'is_active': isActive ? 1 : 0,
      },
    );
    final data = response['data'] ?? response;
    return ProductModel.fromJson(data);
  }

  // Admin
  static Future<void> deleteProduct(int id) async {
    await ApiClient.delete('/product/$id');
  }
}
