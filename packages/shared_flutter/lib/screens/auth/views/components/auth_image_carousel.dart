import 'dart:async';

import 'package:flutter/material.dart';

class AuthImageCarousel extends StatefulWidget {
  final double height;
  final ValueChanged<int>? onPageChanged;

  const AuthImageCarousel({
    super.key,
    this.height = 0.4,
    this.onPageChanged,
  });

  @override
  State<AuthImageCarousel> createState() => _AuthImageCarouselState();
}

class _AuthImageCarouselState extends State<AuthImageCarousel> {
  int _currentPage = 0;
  late final PageController _pageController;
  Timer? _autoScrollTimer;

  final List<String> _images = [
    "assets/images/sign_in/shanghai_skyline_1.jpg",
    "assets/images/sign_in/shanghai_skyline_2.jpg",
    "assets/images/sign_in/shanghai_skyline_3.jpg",
    "assets/images/sign_in/shanghai_skyline_4.jpg",
    "assets/images/sign_in/shanghai_skyline_5.jpg",
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentPage);
    // Notify initial page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onPageChanged?.call(_currentPage);
    });
    // Auto-scroll carousel
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_pageController.hasClients) return;

      final nextPage = (_currentPage + 1) % _images.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * widget.height;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _images.length,
            onPageChanged: (index) {
              if (_currentPage == index) return;
              setState(() => _currentPage = index);
              widget.onPageChanged?.call(index);
            },
            itemBuilder: (context, index) {
              return Image.asset(
                _images[index],
                fit: BoxFit.cover,
                width: double.infinity,
                height: height,
              );
            },
          ),
          // Page indicators
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _images.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: _currentPage == index
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.4),
                    boxShadow: _currentPage == index
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
