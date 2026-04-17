import 'package:flutter/material.dart';
import 'package:expandly/constants.dart';

class ShadcnBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;

  const ShadcnBackButton({
    super.key,
    this.onPressed,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed ?? () => Navigator.pop(context),
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: blackColor20,
            width: 1,
          ),
        ),
        child: const Icon(
          Icons.arrow_back,
          size: 16,
          color: blackColor,
        ),
      ),
    );
  }
}
