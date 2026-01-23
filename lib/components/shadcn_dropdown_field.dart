import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'text_styles.dart';

class ShadcnDropdownField extends StatelessWidget {
  final String? label;
  final String? errorText;
  final String? value;
  final String? hint;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?>? onChanged;
  final EdgeInsetsGeometry? contentPadding;

  const ShadcnDropdownField({
    Key? key,
    required this.items,
    this.label,
    this.errorText,
    this.value,
    this.hint,
    this.onChanged,
    this.contentPadding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTextStyles.fieldLabel(
              context,
              color: errorText != null ? theme.colorScheme.error : null,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: defaultPadding * 0.5),
        ],
        InkWell(
          onTap: () => _openPicker(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: contentPadding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: errorText != null
                    ? theme.colorScheme.error.withOpacity(0.6)
                    : greyColor.withOpacity(0.5),
                width: errorText != null ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: DefaultTextStyle(
                    style: value != null
                        ? theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w500, color: Colors.black)
                        : theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5)),
                    child: Builder(builder: (context) {
                      if (value != null) {
                        final found = items.firstWhere((it) => it.value == value, orElse: () => items.first);
                        return found.child;
                      }
                      return Text(hint ?? 'Select');
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.keyboard_arrow_down, color: theme.colorScheme.onSurface.withOpacity(0.6), size: 20),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: defaultPadding * 0.25),
          Text(
            errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }

  void _openPicker(BuildContext context) {
    showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ...items.map((it) => _buildOption(ctx, it)).toList(),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    ).then((selected) {
      if (selected != null && onChanged != null) onChanged!(selected);
    });
  }

  Widget _buildOption(BuildContext ctx, DropdownMenuItem<String> it) {
    final theme = Theme.of(ctx);
    final isSelected = it.value == value;

    return InkWell(
      onTap: () => Navigator.of(ctx).pop(it.value),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(child: it.child),
            if (isSelected)
              _CheckCircle(
                size: 20,
                color: theme.colorScheme.secondary,
                strokeWidth: 2.0,
              )
          ],
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;

  const _CheckCircle({required this.size, required this.color, this.strokeWidth = 2.0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CheckCirclePainter(color: color, strokeWidth: strokeWidth),
      ),
    );
  }
}

class _CheckCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _CheckCirclePainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double radius = (size.width / 2) - strokeWidth / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, radius, paint);

    final Path path = Path();
    path.moveTo(size.width * 0.33, size.height * 0.53);
    path.lineTo(size.width * 0.48, size.height * 0.68);
    path.lineTo(size.width * 0.72, size.height * 0.38);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
