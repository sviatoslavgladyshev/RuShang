import 'package:flutter/material.dart';
import '../constants.dart';

/// Standardized text styles for the app
class AppTextStyles {
  AppTextStyles._();

  /// Section title style - used for section headings throughout the app
  static TextStyle sectionTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ) ?? const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        );
  }

  /// Section subtitle style - used for secondary section text
  static TextStyle sectionSubtitle(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.6),
        ) ?? TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        );
  }

  /// Card title style - used for card headings
  static TextStyle cardTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ) ?? const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        );
  }

  /// Card subtitle style - used for card secondary text
  static TextStyle cardSubtitle(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall ?? const TextStyle(
          fontSize: 12,
        );
  }

  /// Stat value style - used for displaying statistics numbers
  static TextStyle statValue(BuildContext context, Color color) {
    return Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ) ?? TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: color,
        );
  }

  /// Stat label style - used for statistics labels
  static TextStyle statLabel(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall ?? const TextStyle(
          fontSize: 12,
        );
  }
}

/// Standardized section title widget
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.padding,
    this.action,
  });

  final String title;
  final EdgeInsets? padding;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: defaultPadding / 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.sectionTitle(context),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

