import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/services/auth_api_service.dart';
import 'package:shop/services/service_request_service.dart';
import 'package:shop/services/business_offer_service.dart';
import 'package:shop/models/offer_model.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/utils/business_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
  List<BusinessOfferModel> _myOffers = [];
  List<BusinessModel> _partnershipSuggestions = [];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final isBusiness = AccountTypeManager.isBusiness();
    
    try {
      if (isBusiness) {
        // Load business-specific data including partnership suggestions in parallel
        final myBusinessTitles = BusinessStorage.getPublishedBusinesses()
            .map((b) => b.title)
            .toSet();
        
        final results = await Future.wait([
          BusinessService.getBusinesses(limit: 10),
          AuthApiService.getStats(type: 'business'),
          ServiceRequestService.getBusinessRequests(status: 'pending'),
          BusinessOfferService.getMyOffers(),
        ]);
        
        final allBusinesses = results[0] as List<BusinessModel>;
        final partnershipSuggestions = allBusinesses
            .where((b) => !myBusinessTitles.contains(b.title))
            .toList();
        
        if (mounted) {
          setState(() {
            _businessStats = results[1] as Map<String, dynamic>?;
            _businessRequests = results[2] as List<ServiceRequestModel>;
            _myOffers = results[3] as List<BusinessOfferModel>;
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
      print('Error loading home data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusiness = AccountTypeManager.isBusiness();
    
    if (_isLoading) {
      return Scaffold(
        body: SafeArea(
          child: isBusiness 
              ? const BusinessHomeSkeleton()
              : const HomeSkeleton(),
        ),
      );
    }
    
    if (isBusiness) {
      return BusinessHomeScreen(
        stats: _businessStats,
        businessRequests: _businessRequests,
        myOffers: _myOffers,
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
