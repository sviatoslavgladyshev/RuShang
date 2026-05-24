import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploadService {
  static const String _profileImagesPath = 'profile_images';
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Pick an image from camera or gallery
  /// Returns the picked file, or null if cancelled
  static Future<File?> pickImage(
      {ImageSource source = ImageSource.gallery}) async {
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

  /// Upload a profile image to Firebase Storage.
  static Future<String> uploadProfileImage(File imageFile,
      {String? userId}) async {
    try {
      final fileName = imageFile.path.split('/').last;
      final folder =
          userId == null || userId.isEmpty ? _profileImagesPath : '$_profileImagesPath/$userId';
      final ref = _storage.ref().child(folder).child(fileName);
      await ref.putFile(imageFile);
      return ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Delete a profile image from Firebase Storage.
  static Future<void> deleteProfileImage(String imageUrl) async {
    try {
      await _storage.refFromURL(imageUrl).delete();
    } catch (e) {
      debugPrint('Error deleting image: $e');
    }
  }
}
