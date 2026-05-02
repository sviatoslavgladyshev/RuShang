import 'package:flutter/material.dart';
import '../../../../constants.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final recommendedCardWidth = (screenWidth * 0.44).clamp(150.0, 190.0);
    final recommendedCardHeight =
        _HomeSkeletonMetrics.recommendationCardTotalHeight(
            recommendedCardWidth);
    final trendingCardWidth = (screenWidth * 0.40).clamp(140.0, 180.0);
    final trendingCardHeight =
        _HomeSkeletonMetrics.trendingCardTotalHeight(trendingCardWidth);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SkeletonCarousel(),
          const SizedBox(height: defaultPadding),
          _buildSectionTitleSkeleton(context, width: 110),
          const SizedBox(height: defaultPadding / 2),
          const _SkeletonCategories(),
          const SizedBox(height: defaultPadding),
          _buildSectionTitleWithActionSkeleton(context),
          const SizedBox(height: defaultPadding / 2),
          _SkeletonRecommendationCards(height: recommendedCardHeight),
          const SizedBox(height: defaultPadding),
          _buildSectionTitleSkeleton(context, width: 96),
          const SizedBox(height: defaultPadding / 2),
          _SkeletonTrendingCards(height: trendingCardHeight),
          const SizedBox(height: defaultPadding * 2),
        ],
      ),
    );
  }

  Widget _buildSectionTitleSkeleton(BuildContext context,
      {double width = 120}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: defaultPadding),
      child: _SkeletonBox(
        width: width,
        height: 16,
        borderRadius: 4,
      ),
    );
  }

  Widget _buildSectionTitleWithActionSkeleton(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: defaultPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SkeletonBox(
            width: 150,
            height: 16,
            borderRadius: 4,
          ),
          _SkeletonBox(
            width: 52,
            height: 14,
            borderRadius: 4,
          ),
        ],
      ),
    );
  }
}

class _SkeletonCarousel extends StatelessWidget {
  const _SkeletonCarousel();

  @override
  Widget build(BuildContext context) {
    return const AspectRatio(
      aspectRatio: 1.87,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: defaultPadding),
        child: _SkeletonBox(
          borderRadius: defaultBorderRadious,
        ),
      ),
    );
  }
}

class _SkeletonCategories extends StatelessWidget {
  const _SkeletonCategories();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final chipHeight = (screenWidth * 0.10).clamp(34.0, 42.0);
    return SizedBox(
      height: chipHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 6,
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: defaultPadding / 2),
          child: _SkeletonBox(
            width: 76 + (index.isEven ? 8 : 28),
            height: chipHeight,
            borderRadius: defaultBorderRadious,
          ),
        ),
      ),
    );
  }
}

class _SkeletonRecommendationCards extends StatelessWidget {
  const _SkeletonRecommendationCards({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth * 0.44).clamp(150.0, 190.0);
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: defaultPadding),
          child: _SkeletonRecommendationCard(width: cardWidth),
        ),
      ),
    );
  }
}

class _SkeletonTrendingCards extends StatelessWidget {
  const _SkeletonTrendingCards({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth * 0.40).clamp(140.0, 180.0);
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: defaultPadding),
          child: _SkeletonTrendingCard(width: cardWidth),
        ),
      ),
    );
  }
}

class _SkeletonRecommendationCard extends StatelessWidget {
  const _SkeletonRecommendationCard({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imageHeight = _HomeSkeletonMetrics.recommendationImageHeight(width);
    final contentHeight =
        _HomeSkeletonMetrics.recommendationContentHeight(width);
    final badgeHeight = _HomeSkeletonMetrics.recommendationBadgeHeight(width);
    return Container(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: imageHeight + contentHeight,
            decoration: BoxDecoration(
              color: isDark ? Theme.of(context).cardColor : Colors.white,
              border: Border.all(
                color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
                width: 1.0,
              ),
              borderRadius: BorderRadius.circular(defaultBorderRadious),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBox(
                  height: imageHeight,
                  borderRadius: defaultBorderRadious,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        _SkeletonBox(
                          width: 54,
                          height: 9,
                          borderRadius: 4,
                        ),
                        Spacer(),
                        _SkeletonBox(
                          width: 108,
                          height: 11,
                          borderRadius: 4,
                        ),
                        SizedBox(height: 6),
                        _SkeletonBox(
                          width: 76,
                          height: 11,
                          borderRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: _HomeSkeletonMetrics.recommendationGap(width)),
          _SkeletonBox(
            width: width * 0.58,
            height: badgeHeight,
            borderRadius: defaultBorderRadious / 2,
          ),
        ],
      ),
    );
  }
}

class _SkeletonTrendingCard extends StatelessWidget {
  const _SkeletonTrendingCard({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imageHeight = _HomeSkeletonMetrics.trendingImageHeight(width);
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
          width: 1.0,
        ),
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SkeletonBox(
            height: imageHeight,
            borderRadius: defaultBorderRadious,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _SkeletonBox(
                    width: 50,
                    height: 9,
                    borderRadius: 4,
                  ),
                  Spacer(),
                  _SkeletonBox(
                    width: 110,
                    height: 11,
                    borderRadius: 4,
                  ),
                  SizedBox(height: 6),
                  _SkeletonBox(
                    width: 72,
                    height: 11,
                    borderRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeletonMetrics {
  static double recommendationImageHeight(double width) => width * 10 / 16;
  static double recommendationContentHeight(double width) {
    final vPad = (width * 0.026).clamp(3.0, 6.0);
    final catSize = (width * 0.062).clamp(9.0, 12.0);
    final titleSize = (width * 0.078).clamp(12.0, 15.0);
    final starSize = (width * 0.08).clamp(11.0, 15.0);
    return ((vPad * 2) +
            (catSize * 1.2) +
            (vPad * 0.35) +
            (titleSize * 1.15 * 2) +
            (vPad * 0.35) +
            starSize +
            2)
        .clamp(76.0, 92.0);
  }

  static double recommendationBadgeHeight(double width) =>
      (width * 0.13).clamp(20.0, 26.0);

  static double recommendationGap(double width) =>
      (width * 0.025).clamp(3.0, 5.0);

  static double recommendationCardTotalHeight(double width) =>
      recommendationImageHeight(width) +
      recommendationContentHeight(width) +
      recommendationGap(width) +
      recommendationBadgeHeight(width);

  static double trendingImageHeight(double width) => width * 10 / 16;

  static double trendingContentHeight(double width) {
    final vPad = (width * 0.026).clamp(3.0, 6.0);
    final catSize = (width * 0.06).clamp(9.0, 11.5);
    final titleSize = (width * 0.075).clamp(11.5, 14.0);
    final starSize = (width * 0.078).clamp(10.5, 14.0);
    return ((vPad * 2) +
            (catSize * 1.2) +
            (vPad * 0.35) +
            (titleSize * 1.15 * 2) +
            (vPad * 0.35) +
            starSize +
            2)
        .clamp(72.0, 86.0);
  }

  static double trendingCardTotalHeight(double width) =>
      trendingImageHeight(width) + trendingContentHeight(width);
}

class _SkeletonBox extends StatefulWidget {
  final double? width;
  final double? height;
  final double borderRadius;

  const _SkeletonBox({
    this.width,
    this.height,
    this.borderRadius = 8,
  });

  @override
  State<_SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<_SkeletonBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: _animation.value * 0.15)
                : Colors.black.withValues(alpha: _animation.value * 0.08),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}
