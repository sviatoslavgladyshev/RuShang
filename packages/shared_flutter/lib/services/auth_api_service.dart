import 'package:shop/services/auth_service.dart';
import 'package:shop/services/business_offer_service.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/firebase_backend_service.dart';
import 'package:shop/services/service_request_service.dart';
import 'package:shop/services/user_service.dart';

class AuthApiService {
  static Future<Map<String, dynamic>> sendEmailCode(
      {required String email}) async {
    return {
      'success': false,
      'error': 'Email code flow is not enabled in Firebase mode.'
    };
  }

  static Future<Map<String, dynamic>> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    return {
      'success': false,
      'error': 'Email code flow is not enabled in Firebase mode.'
    };
  }

  static Future<Map<String, dynamic>> registerEmail({
    required String email,
    required String password,
    required String firstName,
    String? lastName,
    String? phone,
  }) async {
    return {
      'success': false,
      'error': 'password-auth-disabled',
    };
  }

  static Future<Map<String, dynamic>> loginEmail({
    required String email,
    required String password,
  }) async {
    return {
      'success': false,
      'error': 'password-auth-disabled',
    };
  }

  static Future<Map<String, dynamic>> registerIndividual({
    required String email,
    required String firstName,
    String? lastName,
    String? phone,
    String? profileImageUrl,
  }) async {
    await UserService.saveUserData(
      firstName: firstName,
      language: await UserService.getCurrentLanguage(),
      additionalData: {
        'email': email,
        'lastName': lastName,
        'phone': phone,
        'profileImageUrl': profileImageUrl,
        'accountType': 'individual',
      },
    );
    return {
      'success': true,
      'data': {'id': FirebaseBackendService.currentUserId}
    };
  }

  static Future<Map<String, dynamic>> registerBusiness({
    required String email,
    required String firstName,
    String? lastName,
    String? phone,
    required String businessName,
    required String businessCategory,
    String? businessDescription,
    String? businessAddress,
    String? businessPhone,
    String? businessWebsite,
    String? businessImage,
    String? targetAudience,
    String? telegram,
    String? wechat,
    String? whatsapp,
    String? instagram,
    List<String>? companyPhotos,
    String? availability,
  }) async {
    final business = await BusinessService.createBusiness(
      title: businessName,
      category: businessCategory,
      description: businessDescription,
      address: businessAddress,
      phone: businessPhone ?? phone,
      website: businessWebsite,
      image: businessImage,
      targetAudience: targetAudience,
      telegram: telegram,
      wechat: wechat,
      whatsapp: whatsapp,
      instagram: instagram,
      availability: availability,
    );

    if (business?.id == null) {
      return {'success': false, 'error': 'business_creation_failed'};
    }

    await UserService.saveUserData(
      firstName: firstName,
      language: await UserService.getCurrentLanguage(),
      additionalData: {
        'email': email,
        'lastName': lastName,
        'phone': phone,
        'accountType': 'business',
        'businessId': business!.id,
        'businessName': businessName,
        'profileImageUrl': businessImage,
      },
    );

    return {
      'success': true,
      'data': {'id': business.id}
    };
  }

  static Future<Map<String, dynamic>> upgradeToBusiness({
    required String businessName,
    required String businessCategory,
    String? businessDescription,
    String? businessAddress,
    String? businessPhone,
    String? businessWebsite,
    String? businessImage,
  }) async {
    final profile = await UserService.getUserData();
    if (profile == null) {
      return {'success': false, 'error': 'not-authenticated'};
    }

    return registerBusiness(
      email: profile['email'] as String? ?? '',
      firstName: profile['firstName'] as String? ?? businessName,
      lastName: profile['lastName'] as String?,
      phone: profile['phone'] as String?,
      businessName: businessName,
      businessCategory: businessCategory,
      businessDescription: businessDescription,
      businessAddress: businessAddress,
      businessPhone: businessPhone,
      businessWebsite: businessWebsite,
      businessImage: businessImage,
    );
  }

  static Future<Map<String, dynamic>> forgotPassword(
      {required String email}) async {
    return {
      'success': false,
      'error': 'password-auth-disabled',
    };
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    return {
      'success': false,
      'error': 'password-auth-disabled',
    };
  }

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return {
      'success': false,
      'error': 'password-auth-disabled',
    };
  }

  static Future<Map<String, dynamic>> deleteAccount() async {
    final success = await AuthService.deleteAccount();
    return {'success': success};
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final data = await UserService.getUserData();
    return {'success': data != null, 'data': data};
  }

  static Future<Map<String, dynamic>> getDashboard() async {
    final data = await getStats(type: 'business');
    return {'success': true, 'data': data['data']};
  }

  static Future<Map<String, dynamic>> getStats({String type = 'user'}) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) {
      return {'success': false, 'error': 'not-authenticated'};
    }

    if (type == 'business') {
      final businesses = await BusinessService.getMyBusinesses();
      final offers = await BusinessOfferService.getMyOffers();
      final requests = await ServiceRequestService.getBusinessRequests();
      final completed = requests
          .where((request) => request.status.value == 'completed')
          .length;
      final total = requests.length;
      final reviews = businesses.fold<int>(
          0, (sum, business) => sum + (business.reviewCount ?? 0));
      final averageRating = businesses.isEmpty
          ? 0.0
          : businesses
                  .map((business) => business.rating ?? 0)
                  .reduce((a, b) => a + b) /
              businesses.length;

      return {
        'success': true,
        'data': {
          'conversionRate':
              total == 0 ? 0 : ((completed / total) * 100).round(),
          'visitors': offers.fold<int>(0, (sum, offer) => sum + offer.views),
          'avgSessionTime': 12,
          'averageRating': double.parse(averageRating.toStringAsFixed(1)),
          'requestsCount': total,
          'completedRequests': completed,
          'reviewsCount': reviews,
        },
      };
    }

    final requests = await ServiceRequestService.getUserRequests();
    return {
      'success': true,
      'data': {
        'requestsCount': requests.length,
        'completedRequests': requests
            .where((request) => request.status.value == 'completed')
            .length,
      },
    };
  }

  static Future<Map<String, dynamic>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? profileImageUrl,
    Map<String, dynamic>? location,
    Map<String, dynamic>? preferences,
  }) async {
    final payload = <String, dynamic>{
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (phone != null) 'phone': phone,
      if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
      if (location != null) 'location': location,
      if (preferences != null) 'preferences': preferences,
    };

    final current = await UserService.getUserData();
    await UserService.saveUserData(
      firstName: firstName ?? current?['firstName'] as String? ?? '',
      language: await UserService.getCurrentLanguage(),
      additionalData: payload,
    );

    return {'success': true};
  }
}
