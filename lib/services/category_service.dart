import 'package:image_picker/image_picker.dart';
import 'package:king_pulsa/models/category_model.dart';
import 'package:king_pulsa/services/api_client.dart';

class CategoryService {
  static Future<List<CategoryModel>> getCategories() async {
    final response = await ApiClient.get('/auth/category/me');
    final List data = response['data'] ?? response;
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }

  static Future<List<CategoryModel>> getAllCategories() async {
    final response = await ApiClient.get('/category');
    final List data = response['data'] ?? response;
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }

  static Future<void> createCategory({
    required String name,
    required String slug,
    XFile? icon,
    bool isActive = true,
  }) async {
    if (icon != null) {
      await ApiClient.uploadFile(
        '/category',
        file: icon,
        fieldName: 'icon',
        extraFields: {
          'name': name,
          'slug': slug,
          'is_active': isActive ? '1' : '0',
        },
      );
    } else {
      await ApiClient.post(
        '/category',
        body: {'name': name, 'slug': slug, 'is_active': isActive},
      );
    }
  }

  static Future<void> updateCategory({
    required int id,
    required String name,
    required String slug,
    XFile? icon,
    required bool isActive,
  }) async {
    if (icon != null) {
      await ApiClient.putFile(
        '/category/$id',
        file: icon,
        fieldName: 'icon',
        extraFields: {
          'name': name,
          'slug': slug,
          'is_active': isActive ? '1' : '0',
        },
      );
    } else {
      await ApiClient.put(
        '/category/$id',
        body: {'name': name, 'slug': slug, 'is_active': isActive},
      );
    }
  }

  static Future<void> deleteCategory(int id) async {
    await ApiClient.delete('/category/$id');
  }
}
