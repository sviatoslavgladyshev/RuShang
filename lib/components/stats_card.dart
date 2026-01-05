import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/core/text_styles.dart';

Widget buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding / 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: defaultPadding / 2),
            Text(
              value,
              style: AppTextStyles.statValue(context, color),
            ),
            const SizedBox(height: defaultPadding / 4),
            Text(
              title,
              style: AppTextStyles.statLabel(context),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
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