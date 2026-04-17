import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';

class CustomLoader extends StatelessWidget {
  final String? message;
  final Color? color;

  const CustomLoader({
    super.key,
    this.message,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Custom animated loader
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (color ?? Theme.of(context).colorScheme.primary).withValues(alpha: 0.1),
              ),
              child: Center(
                child: AppSpinner(
                  size: 12,
                  color: color ?? Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: defaultPadding * 2),
              Text(
                message!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

