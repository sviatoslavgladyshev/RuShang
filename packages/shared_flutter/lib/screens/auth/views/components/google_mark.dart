import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GoogleMark extends StatelessWidget {
  const GoogleMark({
    super.key,
    this.onDark = false,
  });

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: onDark ? Colors.white : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        'assets/icons/Google_Favicon_2025.svg',
        width: 16,
        height: 16,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => Text(
          'G',
          style: TextStyle(
            color: Colors.black.withValues(alpha: 0.88),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
