import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/core/text_styles.dart';

Widget buildStatCard(BuildContext context, String title, String value,
    IconData icon, Color color) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final compactIconSize = MediaQuery.sizeOf(context).width < 380 ? 34.0 : 38.0;
  return AppCard(
    color: isDark ? Theme.of(context).cardColor : Colors.white,
    borderRadius: defaultBorderRadious,
    border: Border.all(
      color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
      width: 1.0,
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: defaultPadding,
      vertical: defaultPadding / 4,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.statLabel(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: AppTextStyles.statValue(context, color),
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: compactIconSize,
              height: compactIconSize,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(icon, color: Colors.white, size: compactIconSize * 0.6),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return buildStatCard(context, title, value, icon, color);
  }
}
