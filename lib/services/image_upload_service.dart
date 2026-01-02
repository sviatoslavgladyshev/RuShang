import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploadService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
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

  /// Upload profile image to Firebase Storage
  /// Returns the download URL of the uploaded image
  static Future<String> uploadProfileImage(File imageFile) async {
    try {
      final user = _auth.currentUser;
      
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Create a reference to the file location
      final String fileName = '${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference ref = _storage.ref().child(_profileImagesPath).child(fileName);

      // Upload the file
      await ref.putFile(imageFile);

      // Get the download URL
      final String downloadURL = await ref.getDownloadURL();

      return downloadURL;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Delete profile image from Firebase Storage
  static Future<void> deleteProfileImage(String imageUrl) async {
    try {
      // Extract the file path from the URL
      final Uri uri = Uri.parse(imageUrl);
      final String path = uri.pathSegments.last;
      
      final Reference ref = _storage.ref().child(_profileImagesPath).child(path);
      await ref.delete();
    } catch (e) {
      // Ignore errors if file doesn't exist
      print('Error deleting image: $e');
    }
  }
}

