import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/recommendation_service.dart';

class AllTrendingScreen extends StatefulWidget {
  const AllTrendingScreen({super.key});

  @override
  State<AllTrendingScreen> createState() => _AllTrendingScreenState();
}

class _AllTrendingScreenState extends State<AllTrendingScreen> {
  bool _isLoading = true;
  List<TrendingBusiness> _trending = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTrending();
  }

  Future<void> _loadTrending() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final trending = await RecommendationService.getTrending(limit: 100);
      if (mounted) {
        setState(() {
          _trending = trending;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.trending_up, size: 18),
            const SizedBox(width: 6),
            Text(l10n.trendingNow),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.retry,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: defaultPadding),
                      AppTextButton(
                        onPressed: _loadTrending,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                )
              : _trending.isEmpty
                  ? Center(
                      child: Text(
                        l10n.trendingNow,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadTrending,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(defaultPadding),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: defaultPadding,
                          mainAxisSpacing: defaultPadding,
                        ),
                        itemCount: _trending.length,
                        itemBuilder: (context, index) {
                          final business = _trending[index];
                          return BusinessCard(
                            image: business.image ?? '',
                            category: business.category,
                            title: business.title,
                            rating: business.rating,
                            reviewCount: business.reviewCount,
                            press: () {
                              Navigator.pushNamed(
                                context,
                                productDetailsScreenRoute,
                                arguments: business.id,
                              );
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}
