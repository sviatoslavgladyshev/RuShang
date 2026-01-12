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
    final base = Theme.of(context).textTheme.titleSmall ?? const TextStyle();
    return base.copyWith(
      fontWeight: weight ?? FontWeight.w700,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      letterSpacing: letterSpacing ?? 0.3,
    );
  }
}
