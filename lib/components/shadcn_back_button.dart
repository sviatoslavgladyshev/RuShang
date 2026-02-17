import 'package:flutter/material.dart';

class ShadcnBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;

  const ShadcnBackButton({super.key, this.onPressed, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.12),
        ),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.arrow_back, size: 18),
        onPressed: onPressed ?? () => Navigator.pop(context),
        splashRadius: 20,
      ),
    );
  }
}
