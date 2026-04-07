import 'package:flutter/material.dart';

/// Reusable text styles used across the app components.
class AppTextStyles {
  /// Field/label text style (used for form labels and small titles).
  ///
  /// Defaults match the visual style used by the project: based on
  /// Theme.textTheme.titleSmall with default weight w700 and letterSpacing 0.3.
  static TextStyle fieldLabel(
    BuildContext context, {
    FontWeight? weight,
    Color? color,
    double? letterSpacing,
  }) {
    // Shadcn-like field label: slightly smaller, medium weight, muted color
    final base = Theme.of(context).textTheme.titleSmall ?? const TextStyle(fontSize: 13);
    return base.copyWith(
      fontSize: base.fontSize ?? 13,
      fontWeight: weight ?? FontWeight.w600,
      color: color ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
      letterSpacing: letterSpacing ?? 0.2,
      height: 1.1,
    );
  }
}
