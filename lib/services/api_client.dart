import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:king_pulsa/utils/storage.dart';
import 'package:image_picker/image_picker.dart';

class ApiClient {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Future<Map<String, String>> get _authHeaders async {
    final token = await Storage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<dynamic> get(String endpoint) async {
    final headers = await _authHeaders;
    var response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    );

    // Jika 401 → coba refresh token lalu retry
    if (response.statusCode == 401) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        final newHeaders = await _authHeaders;
        response = await http.get(
          Uri.parse('$baseUrl$endpoint'),
          headers: newHeaders,
        );
      }
    }

    return _handleResponse(response);
  }

  static Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final headers = withAuth ? await _authHeaders : _headers;
    var response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode == 401 && withAuth) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        final newHeaders = await _authHeaders;
        response = await http.post(
          Uri.parse('$baseUrl$endpoint'),
          headers: newHeaders,
          body: body != null ? jsonEncode(body) : null,
        );
      }
    }

    return _handleResponse(response);
  }

  static Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await _authHeaders;
    var response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode == 401) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        final newHeaders = await _authHeaders;
        response = await http.put(
          Uri.parse('$baseUrl$endpoint'),
          headers: newHeaders,
          body: body != null ? jsonEncode(body) : null,
        );
      }
    }

    return _handleResponse(response);
  }

  static Future<dynamic> delete(String endpoint) async {
    final headers = await _authHeaders;
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  static dynamic _handleResponse(http.Response response) {
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      final message = body['message'] ?? 'Terjadi kesalahan';
      throw Exception(message);
    }
  }

  static Future<bool> _tryRefreshToken() async {
    try {
      final token = await Storage.getToken();
      if (token == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        await Storage.saveToken(body['access_token']);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<dynamic> uploadFile(
    String endpoint, {
    required XFile file,
    required String fieldName,
    Map<String, String>? extraFields,
    bool withAuth = true,
  }) async {
    final token = withAuth ? await Storage.getToken() : null;

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';

    final bytes = await file.readAsBytes();
    request.files.add(
      http.MultipartFile.fromBytes(
        fieldName,
        bytes,
        filename: file.name,
      ),
    );

    if (extraFields != null) {
      request.fields.addAll(extraFields);
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  // PUT dengan multipart
  static Future<dynamic> putFile(
    String endpoint, {
    required XFile file,
    required String fieldName,
    Map<String, String>? extraFields,
  }) async {
    final token = await Storage.getToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';
    }

    request.fields['_method'] = 'PUT';

    final bytes = await file.readAsBytes();
    request.files.add(
      http.MultipartFile.fromBytes(
        fieldName,
        bytes,
        filename: file.path.split('/').last,
      ),
    );

    if (extraFields != null) {
      request.fields.addAll(extraFields);
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }
}
