import 'package:image_picker/image_picker.dart';
import 'package:king_pulsa/models/operator_model.dart';
import 'package:king_pulsa/services/api_client.dart';

class OperatorService {
  static Future<List<OperatorModel>> getOperators() async {
    final response = await ApiClient.get('/auth/operator/me');
    final List data = response['data'] ?? response;
    return data.map((e) => OperatorModel.fromJson(e)).toList();
  }

  static Future<List<OperatorModel>> getAllOperators() async {
    final response = await ApiClient.get('/operator');
    final List data = response['data'] ?? response;
    return data.map((e) => OperatorModel.fromJson(e)).toList();
  }

  static Future<void> createOperator({
    required String name,
    required String code,
    XFile? logo,
    bool isActive = true,
  }) async {
    if (logo != null) {
      await ApiClient.uploadFile(
        '/operator',
        file: logo,
        fieldName: 'logo',
        extraFields: {
          'name': name,
          'code': code,
          'is_active': isActive ? '1' : '0',
        },
      );
    } else {
      await ApiClient.post(
        '/operator',
        body: {'name': name, 'code': code, 'is_active': isActive},
      );
    }
  }

  static Future<void> updateOperator({
    required int id,
    required String name,
    required String code,
    XFile? logo,
    required bool isActive,
  }) async {
    if (logo != null) {
      await ApiClient.putFile(
        '/operator/$id',
        file: logo,
        fieldName: 'logo',
        extraFields: {
          'name': name,
          'code': code,
          'is_active': isActive ? '1' : '0',
        },
      );
    } else {
      await ApiClient.put(
        '/operator/$id',
        body: {'name': name, 'code': code, 'is_active': isActive},
      );
    }
  }

  static Future<void> deleteOperator(int id) async {
    await ApiClient.delete('/operator/$id');
  }
}
