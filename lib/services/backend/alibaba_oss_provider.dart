import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shop/services/backend/storage_provider.dart';

/// Alibaba Cloud OSS Storage Provider
/// Uses OSS REST API for file operations
class AlibabaOSSProvider implements StorageProvider {
  // Get credentials from environment variables
  String get _accessKeyId => dotenv.env['ALIBABA_ACCESS_KEY_ID'] ?? '';
  String get _accessKeySecret => dotenv.env['ALIBABA_ACCESS_KEY_SECRET'] ?? '';
  String get _endpoint => dotenv.env['ALIBABA_OSS_ENDPOINT'] ?? 'oss-cn-shanghai.aliyuncs.com';
  String get _bucketName => dotenv.env['ALIBABA_OSS_BUCKET'] ?? 'orienta-app';
  
  String get _baseUrl => 'https://$_bucketName.$_endpoint';

  @override
  Future<String> uploadFile(
    File file,
    String path, {
    String? userId,
    Map<String, String>? metadata,
  }) async {
    try {
      if (_accessKeyId.isEmpty || _accessKeySecret.isEmpty) {
        throw Exception('Alibaba Cloud credentials not configured');
      }

      String fileUserId = userId ?? 'temp_${DateTime.now().millisecondsSinceEpoch}';
      final String fileName = '${fileUserId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String objectKey = '$path/$fileName';

      // Read file bytes
      final fileBytes = await file.readAsBytes();
      
      // Create OSS request
      final now = DateTime.now().toUtc();
      final date = now.toIso8601String().substring(0, 19).replaceAll('-', '').replaceAll(':', '') + 'Z';
      
      // Build canonicalized resource
      final canonicalizedResource = '/$_bucketName/$objectKey';
      
      // Build headers
      final headers = <String, String>{
        'Date': _formatDate(now),
        'Content-Type': 'image/jpeg',
        'Content-Length': fileBytes.length.toString(),
      };
      
      if (metadata != null) {
        metadata.forEach((key, value) {
          headers['x-oss-meta-$key'] = value;
        });
      }

      // Build signature
      final signature = _buildSignature(
        'PUT',
        canonicalizedResource,
        headers,
        _accessKeySecret,
      );

      // Add authorization header
      headers['Authorization'] = 'OSS $_accessKeyId:$signature';

      // Upload to OSS
      final url = Uri.parse('$_baseUrl/$objectKey');
      final response = await http.put(
        url,
        headers: headers,
        body: fileBytes,
      );

      if (response.statusCode == 200) {
        // Return public URL
        return '$_baseUrl/$objectKey';
      } else {
        throw Exception('OSS upload failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to upload file to Alibaba OSS: $e');
    }
  }

  @override
  Future<void> deleteFile(String url) async {
    try {
      if (_accessKeyId.isEmpty || _accessKeySecret.isEmpty) {
        return; // Silently fail if not configured
      }

      // Extract object key from URL
      final uri = Uri.parse(url);
      final objectKey = uri.path.substring(1); // Remove leading /
      
      final now = DateTime.now().toUtc();
      final canonicalizedResource = '/$_bucketName/$objectKey';
      
      final headers = <String, String>{
        'Date': _formatDate(now),
      };

      final signature = _buildSignature(
        'DELETE',
        canonicalizedResource,
        headers,
        _accessKeySecret,
      );

      headers['Authorization'] = 'OSS $_accessKeyId:$signature';

      final requestUrl = Uri.parse('$_baseUrl/$objectKey');
      final response = await http.delete(
        requestUrl,
        headers: headers,
      );

      if (response.statusCode != 204 && response.statusCode != 200) {
        print('OSS delete failed: ${response.statusCode}');
      }
    } catch (e) {
      print('Error deleting file from Alibaba OSS: $e');
      // Don't throw - file might not exist
    }
  }

  @override
  Future<String?> getFileUrl(String path) async {
    // For OSS, construct URL directly
    return '$_baseUrl/$path';
  }

  String _formatDate(DateTime date) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    final year = date.year.toString();
    final time = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
    
    return '$weekday, $day $month $year $time GMT';
  }

  String _buildSignature(
    String method,
    String canonicalizedResource,
    Map<String, String> headers,
    String secret,
  ) {
    // Build canonicalized headers (sorted, lowercase)
    final canonicalizedHeaders = <String>[];
    headers.forEach((key, value) {
      if (key.toLowerCase().startsWith('x-oss-')) {
        canonicalizedHeaders.add('${key.toLowerCase()}:$value');
      }
    });
    canonicalizedHeaders.sort();
    
    final canonicalizedHeadersStr = canonicalizedHeaders.isEmpty
        ? ''
        : '${canonicalizedHeaders.join('\n')}\n';

    // Build string to sign
    final stringToSign = '$method\n'
        '${headers['Content-MD5'] ?? ''}\n'
        '${headers['Content-Type'] ?? ''}\n'
        '${headers['Date'] ?? ''}\n'
        '$canonicalizedHeadersStr'
        '$canonicalizedResource';

    // Sign with HMAC-SHA1
    final key = utf8.encode(secret);
    final message = utf8.encode(stringToSign);
    final hmac = Hmac(sha1, key);
    final digest = hmac.convert(message);
    final signature = base64Encode(digest.bytes);

    return signature;
  }
}

