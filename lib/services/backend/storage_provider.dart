import 'dart:io';

/// Abstract interface for storage providers
abstract class StorageProvider {
  /// Upload a file and return its URL
  Future<String> uploadFile(
    File file,
    String path, {
    String? userId,
    Map<String, String>? metadata,
  });

  /// Delete a file by URL
  Future<void> deleteFile(String url);

  /// Get a file URL (for existing files)
  Future<String?> getFileUrl(String path);
}

