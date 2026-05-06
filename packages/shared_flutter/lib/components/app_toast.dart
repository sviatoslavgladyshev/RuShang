import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/services/backend_api_service.dart';

class AppToast {
  static OverlayEntry? _activeEntry;

  /// Show a toast with an optional leading [icon].
  static void show(
    BuildContext context, {
    required String message,
    List<List<dynamic>>? icon,
    Duration duration = const Duration(seconds: 3),
    Color backgroundColor = blackColor,
    Color textColor = Colors.white,
  }) {
    _activeEntry?.remove();
    _activeEntry = null;

    final overlay = Overlay.of(context, rootOverlay: true);

    final entry = OverlayEntry(
      builder: (context) {
        return Positioned(
          left: 16,
          right: 16,
          bottom: 44,
          child: IgnorePointer(
            child: _ToastBody(
              message: message,
              icon: icon,
              backgroundColor: backgroundColor,
              textColor: textColor,
            ),
          ),
        );
      },
    );

    _activeEntry = entry;
    overlay.insert(entry);

    Future.delayed(duration, () {
      if (_activeEntry == entry) {
        _activeEntry?.remove();
        _activeEntry = null;
      }
    });
  }

  /// Convenience method: shows a toast for any error, automatically
  /// extracting the [BackendApiException.icon] when available.
  static void showError(
    BuildContext context,
    Object error, {
    Duration duration = const Duration(seconds: 3),
  }) {
    final icon =
        error is BackendApiException ? error.icon : null;
    show(
      context,
      message: error.toString(),
      icon: icon,
      duration: duration,
    );
  }
}

class _ToastBody extends StatelessWidget {
  const _ToastBody({
    required this.message,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  final String message;
  final Color backgroundColor;
  final Color textColor;
  final List<List<dynamic>>? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: icon != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                HugeIcon(
                  icon: icon!,
                  color: textColor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            )
          : Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}
