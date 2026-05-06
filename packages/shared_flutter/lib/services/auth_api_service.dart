import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/backend_api_service.dart';
import 'package:expandly/services/business_offer_service.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/dev_preview.dart';
import 'package:expandly/services/firebase_backend_service.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:expandly/services/user_service.dart';

class AuthApiService {
  static ({String firstName, String? lastName}) _splitFullName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return (firstName: 'User', lastName: null);
    }

    final parts = trimmed.split(RegExp(r'\s+'));
    return (
      firstName: parts.first,
      lastName: parts.length > 1 ? parts.skip(1).join(' ') : null,
    );
  }

  static Future<bool> registerCurrentIndividualFromAuthProfile() async {
    final profile = UserService.getCurrentAuthUserProfile();
    if (profile == null) {
      return false;
    }

    final names = _splitFullName(
      [
        profile['firstName'] as String? ?? '',
        profile['lastName'] as String? ?? '',
      ].where((part) => part.trim().isNotEmpty).join(' '),
    );

    final response = await registerIndividual(
      email: profile['email'] as String? ?? '',
      firstName: names.firstName,
      lastName: names.lastName,
      phone: profile['phone'] as String?,
      profileImageUrl: profile['profileImageUrl'] as String?,
    );

    return response['success'] == true;
  }

  static Future<Map<String, dynamic>> sendEmailCode(
      {required String email}) async {
    try {
      await AuthService.sendEmailCode(email);
      return {'success': true};
    } catch (error) {
      return {'success': false, 'error': AuthService.describeAuthError(error)};
    }
  }

  static Future<Map<String, dynamic>> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    try {
      final verified = await AuthService.verifyEmailCode(email, code);
      return {'success': verified};
    } catch (error) {
      return {'success': false, 'error': AuthService.describeAuthError(error)};
    }
  }

  static Future<Map<String, dynamic>> registerEmail({
    required String email,
    required String password,
    required String firstName,
    String? lastName,
    String? phone,
  }) async {
    try {
      final success = await AuthService.registerWithEmail(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
      return {
        'success': success,
        'data': {'id': FirebaseBackendService.currentUserId},
      };
    } catch (error) {
      return {'success': false, 'error': AuthService.describeAuthError(error)};
    }
  }

  static Future<Map<String, dynamic>> loginEmail({
    required String email,
    required String password,
  }) async {
    try {
      final success = await AuthService.loginWithEmail(email, password);
      return {
        'success': success,
        'data': {'id': FirebaseBackendService.currentUserId},
      };
    } catch (error) {
      return {'success': false, 'error': AuthService.describeAuthError(error)};
    }
  }

  static Future<Map<String, dynamic>> registerIndividual({
    required String email,
    required String firstName,
    String? lastName,
    String? phone,
    String? profileImageUrl,
  }) async {
    try {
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
    } catch (error) {
      return {'success': false, 'error': error.toString()};
    }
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
    try {
      await UserService.saveUserData(
        firstName: firstName,
        language: await UserService.getCurrentLanguage(),
        additionalData: {
          'email': email,
          'lastName': lastName,
          'phone': phone,
          'accountType': 'business',
          'businessName': businessName,
          'profileImageUrl': businessImage,
        },
      );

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
    } catch (error) {
      return {'success': false, 'error': error.toString()};
    }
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
    try {
      final success = await AuthService.forgotPassword(email);
      return {'success': success};
    } catch (error) {
      return {'success': false, 'error': AuthService.describeAuthError(error)};
    }
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    return {
      'success': false,
      'error': 'Use the reset link from your email to choose a new password.',
    };
  }

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final success = await AuthService.changePassword(
        currentPassword,
        newPassword,
      );
      return {'success': success};
    } catch (error) {
      return {'success': false, 'error': AuthService.describeAuthError(error)};
    }
  }

  static Future<Map<String, dynamic>> deleteAccount() async {
    final success = await AuthService.deleteAccount();
    return {'success': success};
  }

  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await BackendApiService.getClient('/client/profile');
      return {'success': true, 'data': response['data']};
    } catch (_) {
      final data = await UserService.getUserData();
      return {'success': data != null, 'data': data};
    }
  }

  static Future<Map<String, dynamic>> getDashboard() async {
    final data = await getStats(type: 'business');
    return {'success': true, 'data': data['data']};
  }

  static Future<Map<String, dynamic>> getStats({String type = 'user'}) async {
    if (isDevPreviewMode()) {
      return {
        'success': true,
        'data': {
          'conversionRate': 42,
          'visitors': 128,
          'avgSessionTime': 18,
          'averageRating': 4.8,
          'requestsCount': 14,
          'completedRequests': 9,
          'reviewsCount': 36,
          'totalRevenue': 12680.0,
          'offerCount': 2,
          'couponRedemptions': 19,
        },
      };
    }

    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) {
      return {'success': false, 'error': 'not-authenticated'};
    }

    if (type == 'business') {
      try {
        final response = await BackendApiService.getBusiness(
          '/business/dashboard',
        );
        final data = Map<String, dynamic>.from(response['data'] as Map);
        final requestCount = (data['totalBookings'] as num?)?.toInt() ??
            (data['requestCount'] as num?)?.toInt() ??
            0;
        final completedRequests =
            (data['completedBookings'] as num?)?.toInt() ??
                (data['completedRequests'] as num?)?.toInt() ??
                0;
        final totalRevenue = (data['totalRevenue'] as num?)?.toDouble() ?? 0;
        return {
          'success': true,
          'data': {
            'conversionRate': requestCount == 0
                ? 0
                : ((completedRequests / requestCount) * 100).round(),
            'visitors': data['couponRedemptions'] ?? data['offerCount'] ?? 0,
            'avgSessionTime': data['averageBookingValue'] ?? 0,
            'averageRating': data['totalReviews'] ?? 0,
            'requestsCount': requestCount,
            'completedRequests': completedRequests,
            'reviewsCount': data['totalReviews'] ?? 0,
            'totalRevenue': totalRevenue,
            ...data,
          },
        };
      } catch (_) {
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
    }

    try {
      final response = await BackendApiService.getClient('/client/profile');
      final data = Map<String, dynamic>.from(response['data'] as Map);
      return {
        'success': true,
        'data': {
          'requestsCount': data['bookingCount'] ?? 0,
          'completedRequests': 0,
          ...data,
        },
      };
    } catch (_) {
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
