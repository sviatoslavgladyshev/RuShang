import 'package:flutter/material.dart';

/// A small selectable button used for timeframe filters.
///
/// - `label` is the visible text.
/// - `selected` highlights the button when true.
/// - `onTap` is invoked when the button is pressed.
class TimeframeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const TimeframeButton({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Use black as primary button color per design request
    final bgColor = selected ? Colors.black : Colors.transparent;
    final textColor = selected ? Colors.white : Colors.black87;
    final textStyle = theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: textColor);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minWidth: 0),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label, style: textStyle),
        ),
      ),
    );
  }
}