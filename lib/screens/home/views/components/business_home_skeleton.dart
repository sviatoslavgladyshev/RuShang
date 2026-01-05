import 'package:flutter/material.dart';
import '../../../../constants.dart';

class BusinessHomeSkeleton extends StatelessWidget {
  const BusinessHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Add space between header and stats cards
        SliverToBoxAdapter(
          child: SizedBox(height: defaultPadding * 1.5),
        ),
        
        // Stats cards skeleton
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            child: _SkeletonStatsGrid(),
          ),
        ),
        
        SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
        
        // Quick actions skeleton
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            child: _SkeletonQuickActions(),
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
              _buildSectionTitleSkeleton(context),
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
      childAspectRatio: 1.5,
      children: List.generate(4, (index) => _SkeletonStatCard()),
    );
  }
}

class _SkeletonStatCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding / 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SkeletonBox(
              width: 32,
              height: 32,
              borderRadius: 16,
            ),
            const SizedBox(height: defaultPadding / 2),
            _SkeletonBox(
              width: 40,
              height: 24,
              borderRadius: 4,
            ),
            const SizedBox(height: defaultPadding / 4),
            _SkeletonBox(
              width: 80,
              height: 14,
              borderRadius: 4,
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonQuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonBox(
          width: 120,
          height: 20,
          borderRadius: 4,
        ),
        const SizedBox(height: defaultPadding / 2),
        Row(
          children: [
            Expanded(
              child: _SkeletonButton(),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: _SkeletonButton(),
            ),
          ],
        ),
        const SizedBox(height: defaultPadding / 2),
        Row(
          children: [
            Expanded(
              child: _SkeletonButton(),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: _SkeletonButton(),
            ),
          ],
        ),
      ],
    );
  }
}

class _SkeletonButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
      child: Center(
        child: _SkeletonBox(
          width: 100,
          height: 16,
          borderRadius: 4,
        ),
      ),
    );
  }
}

class _SkeletonRequestCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: defaultPadding / 2),
      child: ListTile(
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
    return Container(
      width: 280,
      child: Card(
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
                ? Colors.white.withOpacity(_animation.value * 0.15)
                : Colors.black.withOpacity(_animation.value * 0.08),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

