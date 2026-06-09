import 'package:king_pulsa/models/transaction_model.dart';
import 'package:king_pulsa/services/api_client.dart';

class TransactionService {
  static Future<List<TransactionModel>> getMyTransactions() async {
    final response = await ApiClient.get('/auth/transaction/me');
    final List data = response['data'] ?? response;
    return data.map((e) => TransactionModel.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> createTransaction({
    required int productId,
    required String phoneNumber,
  }) async {
    try {
      final response = await ApiClient.post(
        '/auth/transaction',
        body: {'product_id': productId, 'phone_number': phoneNumber},
      );

      return {
        'success': true,
        'message': response['message'] ?? 'Pembelian berhasil',
        'data': response['data'],
        'new_balance': response['new_balance'] ?? 0,
      };
    } catch (e) {
      // Re-throw dengan pesan yang lebih jelas
      rethrow;
    }
  }

  static Future<TransactionModel?> getTransactionStatus(
    int transactionId,
  ) async {
    try {
      final response = await ApiClient.get('/auth/transaction/$transactionId');
      final data = response['data'] ?? response;
      return TransactionModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  static Future<List<TransactionModel>> getAllTransactions() async {
    final response = await ApiClient.get('/transaction');
    final List data = response['data'] ?? response;
    return data.map((e) => TransactionModel.fromJson(e)).toList();
  }

  static Future<void> success(int id) async {
    await ApiClient.put('/transaction/$id/success');
  }

  static Future<void> failed(int id) async {
    await ApiClient.put('/transaction/$id/failed');
  }

  static Future<Map<String, dynamic>> getChartToday() async {
    final response = await ApiClient.get('/transaction/chart/today');
    return response['data'] ?? response;
  }
}
