import 'dart:async';

import 'package:flutter/material.dart';
import 'package:expandly/components/Banner/M/banner_m_style_1.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/Banner/M/banner_m_style_2.dart';
import 'package:expandly/components/Banner/M/banner_m_style_3.dart';
import 'package:expandly/components/Banner/M/banner_m_style_4.dart';
import 'package:expandly/components/dot_indicators.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/offer_model.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/offer_service.dart';

import '../../../../constants.dart';

class OffersCarousel extends StatefulWidget {
  const OffersCarousel({
    super.key,
  });

  @override
  State<OffersCarousel> createState() => _OffersCarouselState();
}

class _OffersCarouselState extends State<OffersCarousel> {
  int _selectedIndex = 0;
  late PageController _pageController;
  Timer? _timer;
  List<Widget> _offers = [];
  List<OfferModel> _offerModels = [];
  bool _isLoading = true;

  // Build offers widgets from Firebase data
  List<Widget> _buildOffersFromData(List<OfferModel> offers) {
    return offers.map((offer) {
      switch (offer.style) {
        case 'style1':
          return BannerMStyle1(
            image: offer.image,
            press: () => Navigator.pushNamed(context, discoverScreenRoute),
          );
        case 'style2':
          return BannerMStyle2(
            image: offer.image,
            discountParcent: offer.discountPercent ?? 0,
            press: () => Navigator.pushNamed(context, discoverScreenRoute),
          );
        case 'style3':
          return BannerMStyle3(
            image: offer.image,
            discountParcent: offer.discountPercent ?? 0,
            press: () => Navigator.pushNamed(context, discoverScreenRoute),
          );
        case 'style4':
          return BannerMStyle4(
            image: offer.image,
            discountParcent: offer.discountPercent ?? 0,
            press: () => Navigator.pushNamed(context, discoverScreenRoute),
          );
        default:
          return BannerMStyle1(
            image: offer.image,
            press: () => Navigator.pushNamed(context, discoverScreenRoute),
          );
      }
    }).toList();
  }

  Future<void> _loadOffers() async {
    try {
      final offers = await OfferService.getOffers();
      if (mounted) {
        setState(() {
          _offerModels = offers;
          _offers = _buildOffersFromData(offers);
          _isLoading = false;
          if (_offers.isNotEmpty) {
            _startAutoScroll();
          }
        });
      }
    } catch (e) {
      print('Error loading offers: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadOffers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Offers are loaded in initState now
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_selectedIndex < _offers.length - 1) {
        _selectedIndex++;
      } else {
        _selectedIndex = 0;
      }

      _pageController.animateToPage(
        _selectedIndex,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AspectRatio(
        aspectRatio: 1.87,
        child: Center(child: AppSpinner()),
      );
    }

    if (_offers.isEmpty) {
      return const SizedBox.shrink();
    }

    return AspectRatio(
      aspectRatio: 1.87,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _offers.length,
            onPageChanged: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            itemBuilder: (context, index) => _offers[index],
          ),
          FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: SizedBox(
                height: 16,
                child: Row(
                  children: List.generate(
                    _offers.length,
                    (index) {
                      return Padding(
                        padding:
                            const EdgeInsets.only(left: defaultPadding / 4),
                        child: DotIndicator(
                          isActive: index == _selectedIndex,
                          activeColor: Colors.white70,
                          inActiveColor: Colors.white54,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
