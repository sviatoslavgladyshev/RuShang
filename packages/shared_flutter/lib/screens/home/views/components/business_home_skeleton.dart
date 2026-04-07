import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';
import '../../../../constants.dart';

class BusinessHomeSkeleton extends StatelessWidget {
  const BusinessHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Add space between header and stats cards
        SliverToBoxAdapter(
          child: SizedBox(height: defaultPadding),
        ),
        
        // Statistics section title
        SliverToBoxAdapter(
          child: _buildSectionTitleSkeleton(context),
        ),
        
        const SliverToBoxAdapter(child: SizedBox(height: defaultPadding / 2)),
        
        // Stats cards skeleton
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            child: _SkeletonStatsGrid(),
          ),
        ),
        
        SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
        
        // Partnership suggestions section title
        SliverToBoxAdapter(
          child: _buildSectionTitleWithActionSkeleton(context),
        ),
        
        // Partnership suggestions skeleton
        SliverToBoxAdapter(
          child: _SkeletonPartnershipSuggestions(),
        ),
        
        SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
        
        // Messages section title with action
        SliverToBoxAdapter(
          child: _buildSectionTitleWithActionSkeleton(context),
        ),

        // Messages list skeleton (vertical list inside card)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            child: _SkeletonMessagesList(),
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
        
        // Pending requests section skeleton
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitleSkeleton(context),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: Column(
                  children: List.generate(3, (index) => _SkeletonRequestCard()),
                ),
              ),
            ],
          ),
        ),
        
        SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
        
        // My offers section skeleton
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitleWithActionSkeleton(context),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: _SkeletonOffersList(),
              ),
            ],
          ),
        ),
        
        SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
      ],
    );
  }

  Widget _buildSectionTitleSkeleton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
      child: Padding(
        padding: const EdgeInsets.only(bottom: defaultPadding / 2),
        child: _SkeletonBox(
          width: 150,
          height: 20,
          borderRadius: 4,
        ),
      ),
    );
  }

  Widget _buildSectionTitleWithActionSkeleton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
      child: Padding(
        padding: const EdgeInsets.only(bottom: defaultPadding / 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _SkeletonBox(
              width: 150,
              height: 20,
              borderRadius: 4,
            ),
            _SkeletonBox(
              width: 60,
              height: 16,
              borderRadius: 4,
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonStatsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: defaultPadding / 2,
      mainAxisSpacing: defaultPadding / 2,
      childAspectRatio: 2.05,
      children: List.generate(4, (index) => _SkeletonStatCard()),
    );
  }
}

class _SkeletonPartnershipSuggestions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding / 4),
        itemCount: 3,
        itemBuilder: (context, index) {
          final isFirst = index == 0;
          final isLast = index == 2;
          return Padding(
            padding: EdgeInsets.only(
              left: isFirst ? defaultPadding : defaultPadding / 4,
              right: isLast ? defaultPadding : defaultPadding / 4,
            ),
            child: _SkeletonPartnershipCard(),
          );
        },
      ),
    );
  }
}

class _SkeletonPartnershipCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 140,
      height: 200,
      child:       AppCard(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: defaultBorderRadious,
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
          width: 1.0,
        ),
        boxShadow: const [],
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: defaultPadding / 1.4,
                bottom: defaultPadding / 2,
              ),
              child: Center(
                child: _SkeletonBox(
                  width: 80,
                  height: 80,
                  borderRadius: 40,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding / 4,
                  vertical: 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _SkeletonBox(
                      width: 80,
                      height: 20,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 2),
                    _SkeletonBox(
                      width: 100,
                      height: 28,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 4),
                    _SkeletonBox(
                      width: 100,
                      height: 24,
                      borderRadius: defaultBorderRadious * 2,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonStatCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      color: isDark ? Theme.of(context).cardColor : Colors.white,
      borderRadius: defaultBorderRadious,
      border: Border.all(
        color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
        width: 1,
      ),
      boxShadow: const [],
      padding: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: defaultPadding,
          vertical: defaultPadding / 3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SkeletonBox(
              width: 80,
              height: 12,
              borderRadius: 4,
            ),
            const SizedBox(height: defaultPadding / 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _SkeletonBox(
                    width: 40,
                    height: 24,
                    borderRadius: 4,
                  ),
                ),
                const SizedBox(width: defaultPadding / 2),
                _SkeletonBox(
                  width: 40,
                  height: 40,
                  borderRadius: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


class _SkeletonRequestCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      color: isDark ? Theme.of(context).cardColor : Colors.white,
      borderRadius: defaultBorderRadious,
      border: Border.all(
        color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
        width: 1,
      ),
      boxShadow: const [],
      margin: const EdgeInsets.only(bottom: defaultPadding / 2),
      padding: EdgeInsets.zero,
      child: AppListTile(
        leading: _SkeletonBox(
          width: 40,
          height: 40,
          borderRadius: 20,
        ),
        title: _SkeletonBox(
          width: 120,
          height: 16,
          borderRadius: 4,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SkeletonBox(
                width: 100,
                height: 12,
                borderRadius: 4,
              ),
              const SizedBox(height: 4),
              _SkeletonBox(
                width: 200,
                height: 12,
                borderRadius: 4,
              ),
            ],
          ),
        ),
        trailing: _SkeletonBox(
          width: 60,
          height: 24,
          borderRadius: 4,
        ),
      ),
    );
  }
}

class _SkeletonOffersList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: defaultPadding / 2),
          child: _SkeletonOfferCard(),
        ),
      ),
    );
  }
}

class _SkeletonOfferCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 280,
      child: AppCard(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: defaultBorderRadious,
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
          width: 1.0,
        ),
        boxShadow: const [],
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _SkeletonBox(
                borderRadius: defaultBorderRadious,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(defaultPadding / 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBox(
                    width: 150,
                    height: 16,
                    borderRadius: 4,
                  ),
                  const SizedBox(height: 8),
                  _SkeletonBox(
                    width: 80,
                    height: 14,
                    borderRadius: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonMessagesList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      color: isDark ? Theme.of(context).cardColor : Colors.white,
      borderRadius: defaultBorderRadious,
      border: Border.all(
        color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
        width: 1,
      ),
      boxShadow: const [],
      padding: EdgeInsets.zero,
      child: Column(
        children: List.generate(4, (index) {
          final isLast = index == 3;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding,
                  vertical: defaultPadding,
                ),
                child: Row(
                  children: [
                    _SkeletonBox(
                      width: 48,
                      height: 48,
                      borderRadius: 24,
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _SkeletonBox(
                                  width: 120,
                                  height: 14,
                                  borderRadius: 4,
                                ),
                              ),
                              const SizedBox(width: defaultPadding / 2),
                              _SkeletonBox(
                                width: 40,
                                height: 12,
                                borderRadius: 6,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _SkeletonBox(
                            width: double.infinity,
                            height: 12,
                            borderRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: defaultPadding / 2),
                    _SkeletonBox(
                      width: 32,
                      height: 18,
                      borderRadius: 9,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                AppDivider(
                  thickness: 1,
                  indent: defaultPadding + 48 + defaultPadding,
                  endIndent: defaultPadding,
                  color: isDark ? Colors.grey[700] : Colors.grey[300],
                ),
            ],
          );
        }),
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

