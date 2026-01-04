import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shop/services/backend/backend_provider_factory.dart';
import 'package:shop/services/backend/storage_provider.dart';

class ImageUploadService {
  static const String _profileImagesPath = 'profile_images';

  /// Pick an image from camera or gallery
  /// Returns the picked file, or null if cancelled
  static Future<File?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null) {
        return null;
      }

      return File(image.path);
    } catch (e) {
      throw Exception('Failed to pick image: $e');
    }
  }

  /// Upload profile image using the appropriate backend provider
  /// Returns the download URL of the uploaded image
  /// [userId] is optional - if provided, uses it instead of current user (for signup flow)
  static Future<String> uploadProfileImage(File imageFile, {String? userId}) async {
    try {
      // Get the appropriate storage provider based on region
      final storageProvider = await BackendProviderFactory.getStorageProvider();
      
      // Upload using the provider
      final downloadURL = await storageProvider.uploadFile(
        imageFile,
        _profileImagesPath,
        userId: userId,
      );

      return downloadURL;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Delete profile image using the appropriate backend provider
  static Future<void> deleteProfileImage(String imageUrl) async {
    try {
      // Get the appropriate storage provider based on region
      final storageProvider = await BackendProviderFactory.getStorageProvider();
      
      // Delete using the provider
      await storageProvider.deleteFile(imageUrl);
    } catch (e) {
      // Ignore errors if file doesn't exist
      print('Error deleting image: $e');
    }
  }
}

