import 'package:king_pulsa/models/top_up_model.dart';
import 'package:king_pulsa/services/api_client.dart';

class TopUpService {
  static Future<List<TopUpModel>> getMyTopUps() async {
    final response = await ApiClient.get('/auth/top-up/me');
    final List data = response['data'] ?? response;
    return data.map((e) => TopUpModel.fromJson(e)).toList();
  }

  static Future<TopUpModel> createTopUp({
    required double amount,
    required String paymentMethod,
  }) async {
    final response = await ApiClient.post(
      '/auth/top-up',
      body: {'amount': amount, 'payment_method': paymentMethod},
    );
    return TopUpModel.fromJson(response['data'] ?? response);
  }

  static Future<List<TopUpModel>> getAllTopUps() async {
    final response = await ApiClient.get('/top-up');
    final List data = response['data'] ?? response;
    return data.map((e) => TopUpModel.fromJson(e)).toList();
  }

  static Future<void> approve(int id) async {
    await ApiClient.put('/top-up/$id/approve');
  }

  static Future<void> reject(int id) async {
    await ApiClient.put('/top-up/$id/reject');
  }
}
