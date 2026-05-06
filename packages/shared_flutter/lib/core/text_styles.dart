import 'package:flutter/material.dart';
import '../constants.dart' show defaultPadding, primaryColor;

/// Standardized text styles for the app
class AppTextStyles {
  AppTextStyles._();

  /// Section title style - used for section headings throughout the app
  static TextStyle sectionTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter',
        ) ?? const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter',
        );
  }

  /// Section subtitle style - used for secondary section text
  static TextStyle sectionSubtitle(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.6),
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
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).textTheme.bodySmall?.color,
          fontFamily: 'Inter',
        ) ?? TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
          color: Theme.of(context).textTheme.bodySmall?.color,
        );
  }
}

/// Standardized section title widget - matches the standard styling used throughout the app
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.action,
    this.icon,
    this.textStyle,
    this.padding,
  });

  final String title;
  final Widget? action;
  final IconData? icon;
  final TextStyle? textStyle;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final style = textStyle ?? AppTextStyles.sectionTitle(context);

    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: defaultPadding),
      child: Row(
        mainAxisAlignment: action != null 
            ? MainAxisAlignment.spaceBetween 
            : MainAxisAlignment.start,
        children: [
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: primaryColor, size: 20),
                  const SizedBox(width: defaultPadding / 2),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: style,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: defaultPadding / 2),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: action!,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

