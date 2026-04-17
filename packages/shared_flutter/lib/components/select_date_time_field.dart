import 'package:flutter/material.dart';
import 'package:expandly/constants.dart';
import 'text_styles.dart';

class SelectDateTimeField extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final IconData icon;
  final String? placeholder;
  final String? errorText;

  const SelectDateTimeField({
    super.key,
    required this.label,
    this.value,
    this.onTap,
    this.icon = Icons.calendar_today,
    this.placeholder,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.fieldLabel(
            context,
            color:
                errorText != null ? Theme.of(context).colorScheme.error : null,
          ),
        ),
        const SizedBox(height: defaultPadding * 0.5),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding,
              vertical: defaultPadding * 0.875,
            ),
            decoration: BoxDecoration(
              color: lightGreyColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: errorText != null
                    ? Theme.of(context).colorScheme.error.withValues(alpha: 0.5)
                    : greyColor.withValues(alpha: 0.5),
                width: errorText != null ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context)
                      .colorScheme
                      .secondary
                      .withValues(alpha: 0.9),
                  size: 20,
                ),
                const SizedBox(width: defaultPadding * 0.75),
                Expanded(
                  child: Text(
                    value ??
                        placeholder ??
                        (icon == Icons.calendar_today
                            ? 'Select date'
                            : 'Select time'),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: value != null
                              ? Colors.black
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.4),
                        ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: defaultPadding * 0.25),
          Text(
            errorText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }
}
