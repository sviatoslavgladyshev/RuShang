import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shop/services/auth_service.dart';
import 'package:shop/services/backend/storage_provider.dart';
import 'package:shop/services/api_service.dart';

/// Storage provider that uploads files via the backend API (/oss/upload)
class BackendApiStorageProvider implements StorageProvider {
  @override
  Future<void> deleteFile(String url) async {
    try {
      final token = await AuthService.currentToken();
      if (token == null) return;

      final uri = Uri.parse('${ApiService.baseUrl}/oss');
      final resp = await http.delete(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'url': url}),
      );

      if (resp.statusCode >= 400) {
        // ignore deletion errors in client - backend will log
        print('BackendApiStorageProvider.deleteFile failed ${resp.statusCode} ${resp.body}');
      }
    } catch (e) {
      print('BackendApiStorageProvider.deleteFile error: $e');
    }
  }

  @override
  Future<String> getFileUrl(String path) async {
    return '${ApiService.baseUrl}/$path';
  }

  @override
  Future<String> uploadFile(File file, String path, {String? userId, Map<String, String>? metadata}) async {
    final token = await AuthService.currentToken();
    if (token == null) throw Exception('User not authenticated');

    final uri = Uri.parse('${ApiService.baseUrl}/oss/upload');
    final request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';

    // attach optional fields
    request.fields['path'] = path;
    if (userId != null) request.fields['userId'] = userId;
    if (metadata != null) request.fields.addAll(metadata);

    final multipartFile = await http.MultipartFile.fromPath('file', file.path);
    request.files.add(multipartFile);

    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);
    if (resp.statusCode >= 400) {
      throw Exception('Upload failed: ${resp.statusCode} ${resp.body}');
    }

    final body = resp.body;
    // Expect response { key, url }
    final Map<String, dynamic> json = body.isNotEmpty ? (jsonDecode(body) as Map<String, dynamic>) : {};
    if (json['url'] != null) return json['url'];
    throw Exception('Invalid upload response');
  }
}
