import 'package:king_pulsa/models/wallet_model.dart';
import 'package:king_pulsa/services/api_client.dart';

class WalletService {
  // User
  static Future<WalletModel> getMyWallet() async {
    final response = await ApiClient.get('/auth/wallet/me');
    return WalletModel.fromJson(response['data'] ?? response);
  }

  // Admin
  static Future<List<WalletModel>> getAllWallets() async {
    final response = await ApiClient.get('/wallet');
    final List data = response['data'] ?? response;
    return data.map((e) => WalletModel.fromJson(e)).toList();
  }

  // Admin - by User ID
  static Future<WalletModel> getWalletByUser(int userId) async {
    final response = await ApiClient.get('/wallet/$userId');
    final data = response['data'] ?? response;
    return WalletModel.fromJson(data);
  }
}
