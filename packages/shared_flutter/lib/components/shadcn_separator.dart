import 'package:flutter/material.dart';

class ShadSeparator extends StatelessWidget {
  final double thickness;
  final EdgeInsetsGeometry margin;
  final BorderRadiusGeometry radius;
  final Color? color;

  const ShadSeparator._internal({
    Key? key,
    required this.thickness,
    required this.margin,
    required this.radius,
    this.color,
  }) : super(key: key);

  factory ShadSeparator.horizontal({
    double thickness = 2,
    EdgeInsetsGeometry margin = EdgeInsets.zero,
    BorderRadiusGeometry radius = const BorderRadius.all(Radius.circular(0)),
    Color? color,
  }) {
    return ShadSeparator._internal(
      thickness: thickness,
      margin: margin,
      radius: radius,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sepColor = color ?? Theme.of(context).dividerColor.withValues(alpha: 0.2);
    return Padding(
      padding: margin,
      child: Container(
        height: thickness,
        decoration: BoxDecoration(
          color: sepColor,
          borderRadius: radius,
        ),
      ),
    );
  }
}
