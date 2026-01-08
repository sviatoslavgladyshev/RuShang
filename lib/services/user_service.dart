import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static const String _usersCollection = 'users';

  /// Save user data to Firestore users collection
  /// 
  /// [firstName] - User's first name (for individual accounts) or business name (for business accounts)
  /// [language] - Selected language code (e.g., 'en', 'ru', 'zh')
  /// [additionalData] - Optional additional user data to save (should include accountType and businessName if business)
  /// 
  /// Returns the document ID if successful, throws exception on error
  static Future<String> saveUserData({
    required String firstName,
    required String language,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final user = _auth.currentUser;
      
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Check if this is a business account
      final accountType = additionalData?['accountType'] as String?;
      final isBusiness = accountType == 'business';
      
      final userData = <String, dynamic>{
        'language': language,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // For business accounts, save businessName instead of firstName
      if (isBusiness) {
        final businessName = additionalData?['businessName'] as String? ?? firstName;
        userData['businessName'] = businessName;
      } else {
        // For individual accounts, save firstName
        userData['firstName'] = firstName;
      }

      // Add additional data if provided
      if (additionalData != null) {
        userData.addAll(additionalData);
      }

      // Save to Firestore
      await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .set(userData, SetOptions(merge: true));

      return user.uid;
    } catch (e) {
      throw Exception('Failed to save user data: $e');
    }
  }

  /// Get current user's language preference
  /// First checks SharedPreferences, then falls back to device locale
  static Future<String> getCurrentLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString('language_code');
      
      if (languageCode != null) {
        return languageCode;
      }
      
      // Fallback to device locale if no preference is saved
      // This would typically be handled by the app's locale system
      return 'en'; // Default fallback
    } catch (e) {
      return 'en'; // Default fallback on error
    }
  }

  /// Update user's language preference
  static Future<void> updateUserLanguage(String languageCode) async {
    try {
      final user = _auth.currentUser;
      
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .update({
        'language': languageCode,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update user language: $e');
    }
  }

  /// Get user data from Firestore
  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      final user = _auth.currentUser;
      
      if (user == null) {
        return null;
      }

      final doc = await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .get();

      if (doc.exists) {
        return doc.data();
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  /// Update user's profile image URL
  static Future<void> updateProfileImageUrl(String imageUrl) async {
    try {
      final user = _auth.currentUser;
      
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .update({
        'profileImageUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update profile image: $e');
    }
  }

  /// Get user data by user ID (for viewing other users' profiles)
  static Future<Map<String, dynamic>?> getUserDataById(String userId) async {
    try {
      final doc = await _firestore
          .collection(_usersCollection)
          .doc(userId)
          .get();

      if (doc.exists) {
        return doc.data();
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }
}

