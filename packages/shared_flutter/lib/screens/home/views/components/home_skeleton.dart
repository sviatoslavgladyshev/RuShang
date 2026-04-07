import 'package:flutter/material.dart';
import '../../../../constants.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Carousel skeleton
          const _SkeletonCarousel(),
          const SizedBox(height: defaultPadding),
          
          // Categories skeleton
          const _SkeletonCategories(),
          const SizedBox(height: defaultPadding * 1.5),
          
          // Section title skeleton
          _buildSectionTitleSkeleton(context),
          const SizedBox(height: defaultPadding / 2),
          
          // Horizontal cards skeleton
          const _SkeletonHorizontalCards(),
          const SizedBox(height: defaultPadding * 1.5),
          
          // Banner skeleton
          const _SkeletonBanner(),
          const SizedBox(height: defaultPadding * 1.5),
          
          // Section title skeleton
          _buildSectionTitleSkeleton(context),
          const SizedBox(height: defaultPadding / 2),
          
          // Horizontal cards skeleton
          const _SkeletonHorizontalCards(),
          const SizedBox(height: defaultPadding * 1.5),
          
          // Section title skeleton  
          _buildSectionTitleSkeleton(context),
          const SizedBox(height: defaultPadding / 2),
          
          // Secondary cards skeleton
          const _SkeletonSecondaryCards(),
          const SizedBox(height: defaultPadding * 2),
        ],
      ),
    );
  }

  Widget _buildSectionTitleSkeleton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
      child: _SkeletonBox(
        width: 120,
        height: 16,
        borderRadius: 4,
      ),
    );
  }
}

class _SkeletonCarousel extends StatelessWidget {
  const _SkeletonCarousel();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.87,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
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
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 6,
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: defaultPadding / 2),
          child: _SkeletonBox(
            width: 80,
            height: 36,
            borderRadius: defaultBorderRadious,
          ),
        ),
      ),
    );
  }
}

class _SkeletonHorizontalCards extends StatelessWidget {
  const _SkeletonHorizontalCards();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: defaultPadding),
          child: _SkeletonCard(),
        ),
      ),
    );
  }
}

class _SkeletonSecondaryCards extends StatelessWidget {
  const _SkeletonSecondaryCards();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 114,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: defaultPadding),
          child: _SkeletonSecondaryCard(),
        ),
      ),
    );
  }
}

class _SkeletonBanner extends StatelessWidget {
  const _SkeletonBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
      child: _SkeletonBox(
        height: 100,
        borderRadius: defaultBorderRadious,
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 140,
      padding: const EdgeInsets.all(8),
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
          // Image placeholder
          _SkeletonBox(
            height: 100,
            borderRadius: defaultBorderRadious,
          ),
          const SizedBox(height: 8),
          // Category
          _SkeletonBox(
            width: 50,
            height: 10,
            borderRadius: 4,
          ),
          const SizedBox(height: 6),
          // Title
          _SkeletonBox(
            width: 100,
            height: 12,
            borderRadius: 4,
          ),
          const Spacer(),
          // Rating
          _SkeletonBox(
            width: 80,
            height: 12,
            borderRadius: 4,
          ),
        ],
      ),
    );
  }
}

class _SkeletonSecondaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 254,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
          width: 1.0,
        ),
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
      child: Row(
        children: [
          // Image placeholder
          _SkeletonBox(
            width: 80,
            height: 80,
            borderRadius: defaultBorderRadious,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBox(
                  width: 50,
                  height: 10,
                  borderRadius: 4,
                ),
                const SizedBox(height: 8),
                _SkeletonBox(
                  width: 120,
                  height: 14,
                  borderRadius: 4,
                ),
                const SizedBox(height: 8),
                _SkeletonBox(
                  width: 80,
                  height: 12,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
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

