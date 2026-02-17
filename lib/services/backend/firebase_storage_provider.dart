import 'dart:io';
import 'package:shop/services/backend/storage_provider.dart';

/// Firebase storage provider removed — use BackendApiStorageProvider instead.
class FirebaseStorageProvider implements StorageProvider {
  @override
  Future<String> uploadFile(File file, String path, {String? userId, Map<String, String>? metadata}) async {
    throw UnsupportedError('FirebaseStorageProvider removed — use BackendApiStorageProvider');
  }

  @override
  Future<void> deleteFile(String url) async {
    // No-op
    return;
  }

  @override
  Future<String?> getFileUrl(String path) async {
    // Not supported
    return null;
  }
}

