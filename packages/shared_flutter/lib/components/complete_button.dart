import 'package:flutter/material.dart';

/// A minimal, flat "complete" button with a centered white checkmark.
///
/// - Rounded corners.
/// - Solid accent background using `Theme.of(context).colorScheme.secondary`.
/// - White check icon centered horizontally and vertically.
/// - No shadows or gradients.
class CompleteButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;
  final String? semanticLabel;

  const CompleteButton({
    Key? key,
    this.onPressed,
    this.size = 56.0,
    this.semanticLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color bg = Theme.of(context).colorScheme.secondary;

    return Semantics(
      button: true,
      label: semanticLabel ?? 'Complete',
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.check,
            color: Colors.white,
            size: size * 0.52,
          ),
        ),
      ),
    );
  }
}
