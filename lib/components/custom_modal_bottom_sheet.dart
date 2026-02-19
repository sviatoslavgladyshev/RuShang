import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';

import '../constants.dart';

Future<dynamic> customModalBottomSheet(
  BuildContext context, {
  bool isDismissible = true,
  double? height,
  required Widget child,
}) {
  return showAppBottomSheet(
    context,
    isDismissible: isDismissible,
    height: height,
    child: child,
  );
}
