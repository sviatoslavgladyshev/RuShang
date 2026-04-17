import 'package:flutter/material.dart';
import 'package:expandly/constants.dart';
import 'text_styles.dart';

class CustomSelectField extends StatefulWidget {
  final String label;
  final String? selectedValue;
  final String? hint;
  final String? errorText;
  final VoidCallback? onTap;
  final bool enabled;
  final IconData? icon;

  const CustomSelectField({
    super.key,
    required this.label,
    this.selectedValue,
    this.hint,
    this.errorText,
    this.onTap,
    this.enabled = true,
    this.icon,
  });

  @override
  State<CustomSelectField> createState() => _CustomSelectFieldState();
}

class _CustomSelectFieldState extends State<CustomSelectField> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.fieldLabel(
            context,
            color: widget.errorText != null
                ? Theme.of(context).colorScheme.error
                : null,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: defaultPadding * 0.5),
        GestureDetector(
          onTap: widget.enabled ? widget.onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding,
              vertical: defaultPadding * 0.875,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.errorText != null
                    ? Theme.of(context).colorScheme.error.withValues(alpha: 0.5)
                    : greyColor.withValues(alpha: 0.5),
                width: widget.errorText != null ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    color: Theme.of(context)
                        .colorScheme
                        .secondary
                        .withValues(alpha: 0.9),
                    size: 20,
                  ),
                  const SizedBox(width: defaultPadding * 0.75),
                ],
                Expanded(
                  child: Text(
                    widget.selectedValue ?? (widget.hint ?? 'Select'),
                    style: widget.selectedValue != null
                        ? Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            )
                        : Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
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
        if (widget.errorText != null) ...[
          const SizedBox(height: defaultPadding * 0.25),
          Text(
            widget.errorText!,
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
