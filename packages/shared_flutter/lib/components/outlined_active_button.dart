import 'package:flutter/material.dart';
import 'package:expandly/components/shadcn_widgets.dart';

import '../constants.dart';

class OutlinedActiveButton extends StatelessWidget {
  const OutlinedActiveButton({
    super.key,
    required this.text,
    required this.press,
    this.isActive = false,
  });

  final String text;
  final VoidCallback press;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return ShadcnGhostButton(
      onPressed: press,
      backgroundColor: isActive ? primaryColor : null,
      textColor: isActive ? Colors.white : null,
      child: Text(text),
    );
  }
}
