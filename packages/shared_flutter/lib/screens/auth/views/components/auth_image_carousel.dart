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
    // Notify initial page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onPageChanged?.call(_currentPage);
    });
    // Auto-scroll carousel
    _startAutoScroll();
  }

  void _startAutoScroll() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _currentPage = (_currentPage + 1) % _images.length;
        });
        widget.onPageChanged?.call(_currentPage);
        _startAutoScroll();
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * widget.height;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: Image.asset(
              _images[_currentPage],
              key: ValueKey<int>(_currentPage),
              fit: BoxFit.cover,
              width: double.infinity,
              height: height,
            ),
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

