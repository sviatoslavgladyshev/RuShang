import 'package:flutter/material.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';

Widget buildLogo(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final logoColor = Theme.of(context).colorScheme.onSurface;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: logoColor,
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: 4),
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: logoColor.withValues(alpha: 0.6),
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: 4),
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: logoColor.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: defaultPadding),
      Text(
        l10n.appName,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    ],
  );
}

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return buildLogo(context);
  }
}
