import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/review_item_card.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/review_model.dart';
import 'package:expandly/services/review_service.dart';

class ProductReviewsScreen extends StatefulWidget {
  final String? businessId;
  
  const ProductReviewsScreen({super.key, this.businessId});

  @override
  State<ProductReviewsScreen> createState() => _ProductReviewsScreenState();
}

class _ProductReviewsScreenState extends State<ProductReviewsScreen> {
  List<ReviewModel> _reviews = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      List<ReviewModel> reviews;
      if (widget.businessId != null) {
        reviews = await ReviewService.getReviewsForBusiness(widget.businessId!);
      } else {
        // Show all reviews if no business ID provided (for demo)
        reviews = await ReviewService.getAllReviews(limit: 20);
      }
      
      if (mounted) {
        setState(() {
          _reviews = reviews;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading reviews: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(AppLocalizations.of(context)!.reviews),
      ),
      body: SafeArea(
        bottom: false,
        child: _isLoading
            ? const Center(child: AppSpinner())
            : _reviews.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.rate_review_outlined,
                      size: 64,
                      color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: defaultPadding),
                    Text(
                      AppLocalizations.of(context)!.noReviews,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: defaultPadding / 2),
                    Text(
                      AppLocalizations.of(context)!.reviewsWillAppearHere,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: defaultPadding / 2),
                    itemCount: _reviews.length,
                itemBuilder: (context, index) {
                      final review = _reviews[index];
                  return ReviewItemCard(
                        userName: review.userName,
                        rating: review.rating,
                        reviewText: review.reviewText,
                        date: review.timeAgo,
                  );
                },
              ),
      ),
    );
  }
}
