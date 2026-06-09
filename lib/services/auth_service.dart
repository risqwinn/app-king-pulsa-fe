import 'package:king_pulsa/models/user_model.dart';
import 'package:king_pulsa/services/api_client.dart';
import 'package:king_pulsa/utils/storage.dart';
import 'package:image_picker/image_picker.dart';

class AuthService {
  static Future<String> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    XFile? avatar,
  }) async {
    dynamic response;

    if (avatar != null) {
      response = await ApiClient.uploadFile(
        '/auth/register',
        file: avatar,
        fieldName: 'avatar',
        extraFields: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
        },
        withAuth: false,
      );
    } else {
      response = await ApiClient.post(
        '/auth/register',
        body: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
        },
        withAuth: false,
      );
    }

    return response['message'] ?? 'Registrasi berhasil';
  }

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post(
      '/auth/login',
      body: {'email': email, 'password': password},
      withAuth: false,
    );

    await Storage.saveToken(response['access_token']);
  }

  static Future<void> logout() async {
    await ApiClient.post('/auth/logout');
    await Storage.deleteToken();
  }

  static Future<UserModel> me() async {
    final response = await ApiClient.get('/auth/me');
    return UserModel.fromJson(response);
  }

  static Future<void> refreshToken() async {
    final response = await ApiClient.post('/auth/refresh');
    await Storage.saveToken(response['access_token']);
  }

  static Future<UserModel> updateProfile({
    String? name,
    String? phone,
    String? password,
    XFile? avatar,
  }) async {
    dynamic response;

    if (avatar != null) {
      response = await ApiClient.uploadFile(
        '/auth/update',
        file: avatar,
        fieldName: 'avatar',
        extraFields: {
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (password != null) 'password': password,
        },
      );
    } else {
      response = await ApiClient.post(
        '/auth/update',
        body: {
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (password != null) 'password': password,
        },
      );
    }

    return UserModel.fromJson(response);
  }
}
