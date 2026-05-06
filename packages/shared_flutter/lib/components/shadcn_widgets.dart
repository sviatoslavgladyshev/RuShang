import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';

// Small set of shadcn-style helper widgets used to gradually migrate UI.
// These intentionally avoid depending on any external shadcn package APIs —
// they provide shadcn-like visual tokens (rounded corners, subtle shadows,
// muted grays) while staying compatible with the current codebase.

class ShadcnPrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool loading;
  final Color? color;

  const ShadcnPrimaryButton(
      {super.key,
      required this.onPressed,
      required this.child,
      this.loading = false,
      this.color});

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? Theme.of(context).colorScheme.secondary;
    final onColor = Theme.of(context).colorScheme.onSecondary;
    final isDisabled = onPressed == null || loading;

    return GestureDetector(
      onTap: isDisabled ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: isDisabled ? bgColor.withValues(alpha: 0.22) : bgColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3))
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: DefaultTextStyle(
          style: TextStyle(
              color: onColor, fontWeight: FontWeight.w700, fontSize: 14),
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: loading ? 0 : 1,
                  child: child,
                ),
                if (loading) AppSpinner(size: 5, color: onColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ShadBadge extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const ShadBadge({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.primary.withValues(alpha: 0.10);
    final textColor = Theme.of(context).colorScheme.onSurface;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: DefaultTextStyle(
          style: TextStyle(
              color: textColor, fontWeight: FontWeight.w600, fontSize: 13),
          child: child,
        ),
      ),
    );
  }
}

class ShadcnGhostButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? backgroundColor;
  final EdgeInsets? padding;
  final Color? textColor;
  final Color? borderColor;
  final double borderWidth;

  const ShadcnGhostButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.backgroundColor,
    this.padding,
    this.textColor,
    this.borderColor,
    this.borderWidth = 1.2,
  });

  @override
  Widget build(BuildContext context) {
    // Darker grey for ghost/skip button to improve visibility
    final border = borderColor ??
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35);
    final defaultTextColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.78);
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: borderWidth),
        ),
        child: DefaultTextStyle(
          style: TextStyle(
              color: textColor ?? defaultTextColor,
              fontWeight: FontWeight.w600,
              fontSize: 14),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class ShadProgress extends StatelessWidget {
  final double value; // expected 0.0 - 1.0
  final double height;
  final Radius radius;
  final Color? color;

  const ShadProgress(
      {super.key,
      required this.value,
      this.height = 8.0,
      this.radius = const Radius.circular(8),
      this.color});

  @override
  Widget build(BuildContext context) {
    final clamped = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final bg = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    final fg = color ?? Theme.of(context).colorScheme.secondary;

    return ClipRRect(
      borderRadius: BorderRadius.all(radius),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Container(
            width: width,
            height: height,
            color: bg,
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: width * clamped,
                  height: height,
                  decoration: BoxDecoration(
                    color: fg,
                    borderRadius: BorderRadius.all(radius),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ShadInputFormField extends FormField<String> {
  ShadInputFormField({
    super.key,
    required String id,
    Widget? label,
    Widget? placeholder,
    Widget? description,
    super.initialValue,
    FormFieldValidator<String?>? validator,
    ValueChanged<String?>? onChanged,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
  }) : super(
          validator: (val) => validator != null ? validator(val ?? '') : null,
          builder: (fieldState) {
            final theme = Theme.of(fieldState.context);
            final labelWidget = label != null
                ? DefaultTextStyle(
                    style: theme.textTheme.bodyLarge ??
                        const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                    child: label)
                : const SizedBox.shrink();

            final descriptionWidget = description != null
                ? Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: DefaultTextStyle(
                      style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.7)) ??
                          const TextStyle(fontSize: 12, color: Colors.black54),
                      child: description,
                    ),
                  )
                : const SizedBox.shrink();

            String? hintText;
            if (placeholder is Text) hintText = placeholder.data;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelWidget,
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: fieldState.value,
                  onChanged: (v) {
                    fieldState.didChange(v);
                    if (onChanged != null) onChanged(v);
                  },
                  enabled: enabled,
                  keyboardType: keyboardType,
                  obscureText: obscureText,
                  decoration: InputDecoration(
                    hintText: hintText,
                    filled: true,
                    fillColor:
                        theme.colorScheme.onSurface.withValues(alpha: 0.03),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none),
                    errorText: fieldState.errorText,
                  ),
                ),
                descriptionWidget,
              ],
            );
          },
        );
}

class ShadCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final Widget? label;
  final Widget? sublabel;

  const ShadCheckbox(
      {super.key,
      required this.value,
      this.onChanged,
      this.label,
      this.sublabel});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged?.call(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppCheckbox(
              value: value,
              onChanged: onChanged != null ? (v) => onChanged!(v) : null,
              activeColor: Colors.black,
            ),
            Flexible(
              fit: FlexFit.loose,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (label != null)
                    DefaultTextStyle(
                        style: TextStyle(
                            color: textColor, fontWeight: FontWeight.w600),
                        child: label!),
                  if (sublabel != null) ...[
                    const SizedBox(height: 4),
                    DefaultTextStyle(
                        style: TextStyle(
                            color: textColor.withValues(alpha: 0.7),
                            fontSize: 12),
                        child: sublabel!),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
