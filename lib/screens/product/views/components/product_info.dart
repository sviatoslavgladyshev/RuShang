import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/utils/translation_service.dart';

import '../../../../constants.dart';
import 'product_availability_tag.dart';

class ProductInfo extends StatefulWidget {
  const ProductInfo({
    super.key,
    required this.title,
    required this.brand,
    required this.description,
    required this.rating,
    required this.numOfReviews,
    required this.isAvailable,
  });

  final String title, brand, description;
  final double rating;
  final int numOfReviews;
  final bool isAvailable;

  @override
  State<ProductInfo> createState() => _ProductInfoState();
}

class _ProductInfoState extends State<ProductInfo> {
  String? _translatedTitle;
  String? _translatedDescription;
  bool _isTranslating = false;
  bool _showOriginal = false;
  String? _translationError;
  String? _detectedSourceLanguage;
  bool _hasInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      _hasInitialized = true;
      // Use post-frame callback to ensure context is fully ready
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
    _autoTranslate();
        }
      });
    }
  }

  Future<void> _autoTranslate() async {
    try {
    final locale = Localizations.localeOf(context);
    final targetLanguage = locale.languageCode;
    
    // Detect source language
    _detectedSourceLanguage = TranslationService.detectSourceLanguage(
      '${widget.title} ${widget.description}',
    );
      
      print('Auto-translate: source=$_detectedSourceLanguage, target=$targetLanguage');
    
    // Only translate if target language is different from source
    if (targetLanguage == _detectedSourceLanguage) {
        print('Languages match, skipping translation');
        return;
      }
      
      // Skip if description is empty
      if (widget.description.isEmpty) {
        print('Description is empty, skipping translation');
      return;
    }
    
    setState(() {
      _isTranslating = true;
        _translationError = null;
      });

      // Create list of proper names that should never be translated
      // Brand name and product name (title) are proper variables
      final properNames = [
        widget.brand,
        widget.title, // Product name should not be translated
      ];
      
      print('Translating description: "${widget.description.substring(0, widget.description.length > 50 ? 50 : widget.description.length)}..."');
      
      // Don't translate the title - it IS the product name and should remain unchanged
      // Only translate the description, preserving brand and product names within it
      final translatedDescription = await TranslationService.translateWithProperNames(
        widget.description,
        _detectedSourceLanguage!,
        targetLanguage,
        explicitProperNames: properNames,
      );

      print('Translation successful: "${translatedDescription.substring(0, translatedDescription.length > 50 ? 50 : translatedDescription.length)}..."');

      if (mounted) {
        setState(() {
          // Title stays as original (it's the product name)
          _translatedTitle = null; // Don't translate product name
          _translatedDescription = translatedDescription;
          _isTranslating = false;
          _translationError = null;
        });
      }
    } catch (e, stackTrace) {
      print('Translation error: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _translationError = 'Translation failed: ${e.toString()}';
          _isTranslating = false;
        });
      }
    }
  }

  void _toggleOriginal() {
    setState(() {
      _showOriginal = !_showOriginal;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Title is always shown as original (it's the product name)
    final displayTitle = widget.title;
    final displayDescription = _showOriginal || _translatedDescription == null
        ? widget.description
        : _translatedDescription!;
    final hasTranslation = _translatedDescription != null;

    return SliverPadding(
      padding: const EdgeInsets.all(defaultPadding),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.brand.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: defaultPadding / 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    displayTitle,
                    maxLines: 2,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
              ),
            const SizedBox(height: defaultPadding),
            Row(
              children: [
                ProductAvailabilityTag(isAvailable: widget.isAvailable),
                const Spacer(),
                SvgPicture.asset("assets/icons/Star_filled.svg"),
                const SizedBox(width: defaultPadding / 4),
                Text(
                  "${widget.rating} ",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Text(l10n.reviewsCount(widget.numOfReviews))
              ],
            ),
            const SizedBox(height: defaultPadding),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.productInfo,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium!
                      .copyWith(fontWeight: FontWeight.w500),
                ),
                if (_isTranslating)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: defaultPadding / 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    displayDescription,
                    style: const TextStyle(height: 1.4),
                  ),
                ),
                if (hasTranslation && !_isTranslating)
                  IconButton(
                    icon: Icon(
                      _showOriginal ? Icons.translate : Icons.language,
                      size: 20,
                    ),
                    tooltip: _showOriginal ? l10n.showTranslated : l10n.showOriginal,
                    onPressed: _toggleOriginal,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            if (hasTranslation && !_showOriginal && !_isTranslating)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.translatedText,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6),
                      ),
                ),
              ),
            if (_translationError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${l10n.translationFailed}: ${_translationError}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              ),
            const SizedBox(height: defaultPadding / 2),
          ],
        ),
      ),
    );
  }
}
