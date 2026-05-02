import 'package:flutter/widgets.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/services/auth_api_service.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:expandly/services/business_offer_service.dart';
import 'package:expandly/services/coupon_service.dart';
import 'package:expandly/models/product_model.dart';

import 'components/home_skeleton.dart';
import 'components/business_home_skeleton.dart';
import 'business_home.dart';
import 'individual_home.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  List<BusinessModel> _popularBusinesses = [];
  List<BusinessModel> _featuredBusinesses = [];
  List<BusinessModel> _recommendedBusinesses = [];
  List<BusinessModel> _mostPopularBusinesses = [];
  List<ServiceRequestModel> _recentRequests = [];

  // Business-specific data
  Map<String, dynamic>? _businessStats;
  List<ServiceRequestModel> _businessRequests = [];
  List<CouponModel> _businessCoupons = [];
  List<BusinessOfferModel> _myOffers = [];
  List<BusinessModel> _myBusinesses = [];
  List<BusinessModel> _partnershipSuggestions = [];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final isBusiness = ProductContext.isBusinessApp;

    try {
      if (isBusiness) {
        final results = await Future.wait([
          AuthApiService.getStats(type: 'business'),
          ServiceRequestService.getBusinessRequests(),
          CouponService.getMyCoupons(),
          BusinessOfferService.getMyOffers(),
          BusinessService.getBusinesses(limit: 20),
          BusinessService.getMyBusinesses(),
        ]);

        final allBusinesses = results[4] as List<BusinessModel>;
        final myBusinesses = results[5] as List<BusinessModel>;
        final myBusinessIds = myBusinesses
            .map((business) => business.id)
            .whereType<String>()
            .toSet();
        final partnershipSuggestions = allBusinesses
            .where((business) =>
                business.id != null && !myBusinessIds.contains(business.id))
            .toList();

        if (mounted) {
          setState(() {
            _businessStats = results[0] as Map<String, dynamic>?;
            _businessRequests = results[1] as List<ServiceRequestModel>;
            _businessCoupons = results[2] as List<CouponModel>;
            _myOffers = results[3] as List<BusinessOfferModel>;
            _myBusinesses = myBusinesses;
            _partnershipSuggestions = partnershipSuggestions;
            _isLoading = false;
          });
        }
      } else {
        // Load individual user data
        final results = await Future.wait([
          BusinessService.getPopularBusinesses(limit: 10),
          BusinessService.getFeaturedBusinesses(limit: 10),
          BusinessService.getRecommendedBusinesses(limit: 10),
          BusinessService.getPopularBusinesses(limit: 10),
          ServiceRequestService.getRecentUserRequests(limit: 5),
        ]);

        if (mounted) {
          setState(() {
            _popularBusinesses = results[0] as List<BusinessModel>;
            _featuredBusinesses = results[1] as List<BusinessModel>;
            _recommendedBusinesses = results[2] as List<BusinessModel>;
            _mostPopularBusinesses = results[3] as List<BusinessModel>;
            _recentRequests = results[4] as List<ServiceRequestModel>;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading home data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusiness = ProductContext.isBusinessApp;

    if (_isLoading) {
      return AppScaffold(
        useSafeArea: false,
        body: isBusiness ? const BusinessHomeSkeleton() : const HomeSkeleton(),
      );
    }

    if (isBusiness) {
      return BusinessHomeScreen(
        stats: _businessStats,
        businessRequests: _businessRequests,
        businessCoupons: _businessCoupons,
        myOffers: _myOffers,
        hasBusinesses: _myBusinesses.isNotEmpty,
        partnershipSuggestions: _partnershipSuggestions,
        onRefresh: _loadAllData,
      );
    } else {
      return IndividualHomeScreen(
        popularBusinesses: _popularBusinesses,
        featuredBusinesses: _featuredBusinesses,
        recommendedBusinesses: _recommendedBusinesses,
        mostPopularBusinesses: _mostPopularBusinesses,
        recentRequests: _recentRequests,
        onRefresh: _loadAllData,
      );
    }
  }
}
