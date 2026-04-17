import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expandly/services/firebase_backend_service.dart';
import 'package:expandly/utils/account_type_manager.dart';

class UserService {
  static ({String firstName, String? lastName}) _splitDisplayName(
    String? displayName,
  ) {
    final trimmed = displayName?.trim() ?? '';
    if (trimmed.isEmpty) {
      return (firstName: 'User', lastName: null);
    }

    final parts = trimmed.split(RegExp(r'\s+'));
    final firstName = parts.first;
    final lastName = parts.length > 1 ? parts.skip(1).join(' ') : null;
    return (firstName: firstName, lastName: lastName);
  }

  static Map<String, dynamic>? getCurrentAuthUserProfile() {
    final user = FirebaseBackendService.auth.currentUser;
    if (user == null) return null;

    final names = _splitDisplayName(user.displayName);
    final emailPrefix = user.email?.split('@').first.trim();
    final fallbackFirstName = emailPrefix != null && emailPrefix.isNotEmpty
        ? emailPrefix
        : names.firstName;

    return <String, dynamic>{
      'id': user.uid,
      'displayName': user.displayName,
      'firstName': fallbackFirstName,
      'lastName': names.lastName,
      'email': user.email,
      'phone': user.phoneNumber,
      'profileImageUrl': user.photoURL,
    }..removeWhere((_, value) => value == null);
  }

  static Future<bool> currentUserDocumentExists() async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return false;

    final snapshot = await FirebaseBackendService.users.doc(userId).get();
    return snapshot.exists;
  }

  static Future<String> ensureCurrentUserDocument({
    String? accountType,
  }) async {
    final profile = getCurrentAuthUserProfile();
    if (profile == null) {
      throw Exception('No authenticated user found');
    }

    final existing =
        await FirebaseBackendService.users.doc(profile['id'] as String).get();
    final existingData = existing.data() ?? const <String, dynamic>{};

    final firstName =
        (existingData['firstName'] as String?)?.trim().isNotEmpty == true
            ? existingData['firstName'] as String
            : (profile['firstName'] as String? ?? 'User');

    final additionalData = <String, dynamic>{
      'email': profile['email'],
      'phone': existingData['phone'] ?? profile['phone'],
      'lastName':
          (existingData['lastName'] as String?)?.trim().isNotEmpty == true
              ? existingData['lastName']
              : profile['lastName'],
      'profileImageUrl':
          (existingData['profileImageUrl'] as String?)?.trim().isNotEmpty ==
                  true
              ? existingData['profileImageUrl']
              : profile['profileImageUrl'],
      'accountType': accountType ?? existingData['accountType'],
    }..removeWhere((_, value) => value == null);

    return saveUserData(
      firstName: firstName,
      language: await getCurrentLanguage(),
      additionalData: additionalData,
    );
  }

  static Future<String> saveUserData({
    required String firstName,
    required String language,
    Map<String, dynamic>? additionalData,
  }) async {
    final user = FirebaseBackendService.auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user found');
    }

    final existing = await FirebaseBackendService.users.doc(user.uid).get();
    final payload = <String, dynamic>{
      'firstName': firstName,
      'language': language,
      'email': additionalData?['email'] ?? user.email,
      'phone': additionalData?['phone'] ?? user.phoneNumber,
      'emailVerified': user.emailVerified,
      'profileImageUrl': additionalData?['profileImageUrl'],
      'updatedAt': FieldValue.serverTimestamp(),
      ...?additionalData,
    }..removeWhere((_, value) => value == null);

    if (!existing.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await FirebaseBackendService.users.doc(user.uid).set(
          payload,
          SetOptions(merge: true),
        );

    final accountType = payload['accountType'] as String?;
    if (accountType != null) {
      AccountTypeManager.setAccountType(accountType);
    }

    return user.uid;
  }

  static Future<String> getCurrentLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('language_code') ?? 'en';
    } catch (_) {
      return 'en';
    }
  }

  static Future<void> updateUserLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', languageCode);

    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return;

    await FirebaseBackendService.users.doc(userId).set(
      {
        'language': languageCode,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final user = FirebaseBackendService.auth.currentUser;
    if (user == null) return null;

    final data = await FirebaseBackendService.getCurrentUserData();
    if (data != null) {
      return ensureBusinessProfileLinked(data);
    }

    return <String, dynamic>{
      'id': user.uid,
      'email': user.email,
      'phone': user.phoneNumber,
      'firstName': user.displayName,
      'accountType': AccountTypeManager.getAccountType(),
      'emailVerified': user.emailVerified,
    }..removeWhere((_, value) => value == null);
  }

  static Future<void> updateProfileImageUrl(String imageUrl) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) {
      throw Exception('No authenticated user found');
    }

    await FirebaseBackendService.users.doc(userId).set(
      {
        'profileImageUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  static Future<Map<String, dynamic>?> getUserDataById(String userId) async {
    return FirebaseBackendService.getUserDataById(userId);
  }

  static Future<Map<String, dynamic>?> ensureBusinessProfileLinked(
    Map<String, dynamic>? userData,
  ) async {
    final user = FirebaseBackendService.auth.currentUser;
    if (user == null || userData == null) return userData;
    if (userData['accountType'] != 'business') return userData;

    final linkedBusinessId = userData['businessId'] as String?;
    var business = linkedBusinessId == null || linkedBusinessId.isEmpty
        ? null
        : await FirebaseBackendService.getBusinessById(linkedBusinessId);

    business ??= await FirebaseBackendService.getPrimaryBusinessForOwner(user.uid);
    if (business == null || business.id == null) {
      return userData;
    }

    final needsUpdate =
        linkedBusinessId != business.id ||
        userData['businessName'] != business.title ||
        userData['profileImageUrl'] != business.image;
    if (!needsUpdate) {
      return {
        ...userData,
        'businessId': business.id,
        'businessName': business.title,
        'profileImageUrl': business.image,
      };
    }

    final updated = {
      ...userData,
      'businessId': business.id,
      'businessName': business.title,
      'profileImageUrl': business.image,
      'accountType': 'business',
    };

    await saveUserData(
      firstName: userData['firstName'] as String? ?? business.title,
      language: await getCurrentLanguage(),
      additionalData: updated,
    );

    return updated;
  }

  static Future<bool> currentBusinessProfileExists() async {
    final userData = await getUserData();
    if (userData == null || userData['accountType'] != 'business') {
      return false;
    }

    final businessId = userData['businessId'] as String?;
    if (businessId != null && businessId.isNotEmpty) {
      final business = await FirebaseBackendService.getBusinessById(businessId);
      if (business != null) {
        return true;
      }
    }

    final ownerId = FirebaseBackendService.currentUserId;
    if (ownerId == null) return false;
    final primaryBusiness =
        await FirebaseBackendService.getPrimaryBusinessForOwner(ownerId);
    return primaryBusiness != null;
  }
}
