import 'package:flutter/material.dart';
import 'package:shop/constants.dart';

/// Creates a custom page route with smooth fade and slide animation
/// Better than the default MaterialPageRoute slide animation
PageRoute<T> createCustomPageRoute<T>({
  required Widget child,
  RouteSettings? settings,
  bool fullscreenDialog = false,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    fullscreenDialog: fullscreenDialog,
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Smooth fade + slide from right with easing
      // Using a more elegant curve for smoother animation
      const begin = Offset(0.3, 0.0); // Reduced from 1.0 for subtler slide
      const end = Offset.zero;
      const curve = Curves.easeOutCubic;

      // Slide animation
      final slideTween = Tween(begin: begin, end: end).chain(
        CurveTween(curve: curve),
      );

      // Fade animation with faster fade-in
      final fadeTween = Tween<double>(begin: 0.0, end: 1.0).chain(
        CurveTween(curve: Curves.easeOut),
      );

      return SlideTransition(
        position: animation.drive(slideTween),
        child: FadeTransition(
          opacity: animation.drive(fadeTween),
          child: child,
        ),
      );
    },
    transitionDuration: defaultDuration,
    reverseTransitionDuration: defaultDuration,
  );
}

