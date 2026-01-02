import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/utils/translation_service.dart';

import '../constants.dart';

class ReviewItemCard extends StatefulWidget {
  const ReviewItemCard({
    super.key,
    required this.userName,
    required this.rating,
    required this.reviewText,
    required this.date,
    this.userAvatar,
  });

  final String userName;
  final double rating;
  final String reviewText;
  final String date;
  final String? userAvatar;

  @override
  State<ReviewItemCard> createState() => _ReviewItemCardState();
}

class _ReviewItemCardState extends State<ReviewItemCard> {
  bool _isTranslated = false;
  bool _isTranslating = false;
  String? _translatedText;
  String? _translationError;

  Future<void> _translateText() async {
    if (_isTranslated) {
      // Toggle back to original
      setState(() {
        _isTranslated = false;
        _translatedText = null;
        _translationError = null;
      });
      return;
    }

    setState(() {
      _isTranslating = true;
      _translationError = null;
    });

    try {
      // Get current locale
      final locale = Localizations.localeOf(context);
      final targetLanguage = locale.languageCode;

      // Limit text length to avoid URL length issues
      final textToTranslate = widget.reviewText.length > 500 
          ? widget.reviewText.substring(0, 500) 
          : widget.reviewText;
      
      // Detect source language
      final sourceLanguage = TranslationService.detectSourceLanguage(textToTranslate);
      
      // Only translate if languages are different
      if (sourceLanguage == targetLanguage) {
        setState(() {
          _isTranslating = false;
          _translationError = 'Source and target languages are the same';
        });
        return;
      }
      
      // Use TranslationService with proper name preservation
      // Extract potential proper names (user names, brand names, etc.)
      final properNames = <String>[];
      
      // Extract user name if it looks like a proper name
      if (widget.userName.isNotEmpty && 
          (widget.userName[0].toUpperCase() == widget.userName[0] || 
           widget.userName.contains(' '))) {
        properNames.add(widget.userName);
      }
      
      // Use TranslationService
      final translatedText = await TranslationService.translateWithProperNames(
        textToTranslate,
        sourceLanguage,
        targetLanguage,
        explicitProperNames: properNames.isNotEmpty ? properNames : null,
      );
      
      if (mounted) {
          setState(() {
            _translatedText = translatedText;
            _isTranslated = true;
            _isTranslating = false;
          _translationError = null;
        });
      }
    } catch (e, stackTrace) {
      print('Review translation error: $e');
      print('Stack trace: $stackTrace');
      
      if (mounted) {
        setState(() {
          _translationError = e.toString().replaceAll('Exception: ', '');
          _isTranslating = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context)!.translationFailed}: ${_translationError ?? "Unknown error"}',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final displayText = _isTranslated && _translatedText != null
        ? _translatedText!
        : widget.reviewText;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: defaultPadding / 2,
      ),
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: widget.userAvatar != null
                      ? ClipOval(
                          child: Image.network(
                            widget.userAvatar!,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.person,
                                size: 20,
                                color: Theme.of(context).colorScheme.primary,
                              );
                            },
                          ),
                        )
                      : Icon(
                          Icons.person,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                ),
                const SizedBox(width: defaultPadding / 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userName,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      RatingBarIndicator(
                        rating: widget.rating,
                        itemBuilder: (context, index) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        itemCount: 5,
                        itemSize: 14,
                      ),
                    ],
                  ),
                ),
                Text(
                  widget.date,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                      ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding / 2),
            Text(
              displayText,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (_isTranslated && _translatedText != null) ...[
              const SizedBox(height: defaultPadding / 4),
              Text(
                l10n.translatedText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ] else if (!_isTranslated) ...[
              const SizedBox(height: defaultPadding / 4),
              Text(
                l10n.originalText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ],
            const SizedBox(height: defaultPadding / 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_isTranslating)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: defaultPadding / 2),
                        Text(
                          l10n.translating,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                else
                  TextButton.icon(
                    onPressed: _translateText,
                    icon: Icon(
                      _isTranslated ? Icons.close : Icons.translate,
                      size: 18,
                    ),
                    label: Text(
                      _isTranslated ? l10n.showOriginal : l10n.translate,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

