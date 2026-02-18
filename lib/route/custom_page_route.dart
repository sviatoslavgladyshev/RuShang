import 'package:flutter/material.dart';
import 'package:shop/constants.dart';

/// Creates a custom page route with beautiful fade, scale, and slide animation
/// Modern, smooth animation that feels premium
PageRoute<T> createCustomPageRoute<T>({
  required Widget child,
  RouteSettings? settings,
  bool fullscreenDialog = false,
  TransitionType transitionType = TransitionType.fade,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    fullscreenDialog: fullscreenDialog,
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      switch (transitionType) {
        case TransitionType.slideFadeScale:
          return _buildSlideFadeScaleTransition(animation, child);
        case TransitionType.fadeScale:
          return _buildFadeScaleTransition(animation, child);
        case TransitionType.slideFade:
          return _buildSlideFadeTransition(animation, child);
        case TransitionType.fade:
          return _buildFadeTransition(animation, child);
        default:
          return _buildFadeTransition(animation, child);
      }
    },
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
  );
}

/// Beautiful combination of fade, scale, and subtle slide
Widget _buildSlideFadeScaleTransition(Animation<double> animation, Widget child) {
  // Elegant curve for smooth, natural feeling animation
  const curve = Curves.easeOutCubic;
  
  // Fade animation - starts at 0.7 for smoother transition
  final fadeAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 1.0, curve: curve),
    ),
  );

  // Scale animation - subtle zoom in effect
  final scaleAnimation = Tween<double>(begin: 0.96, end: 1.0).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 1.0, curve: Curves.easeOut),
    ),
  );

  // Slide animation - subtle horizontal movement
  final slideAnimation = Tween<Offset>(
    begin: const Offset(0.15, 0.0),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 1.0, curve: curve),
    ),
  );

  return FadeTransition(
    opacity: fadeAnimation,
    child: ScaleTransition(
      scale: scaleAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: child,
      ),
    ),
  );
}

/// Fade and scale only (for modal-like screens)
Widget _buildFadeScaleTransition(Animation<double> animation, Widget child) {
  final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
    ),
  );

  final scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
    CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    ),
  );

  return FadeTransition(
    opacity: fadeAnimation,
    child: ScaleTransition(
      scale: scaleAnimation,
      child: child,
    ),
  );
}

/// Slide and fade (for list-like navigation)
Widget _buildSlideFadeTransition(Animation<double> animation, Widget child) {
  final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
    ),
  );

  final slideAnimation = Tween<Offset>(
    begin: const Offset(0.2, 0.0),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    ),
  );

  return FadeTransition(
    opacity: fadeAnimation,
    child: SlideTransition(
      position: slideAnimation,
      child: child,
    ),
  );
}

/// Pure fade transition (no slide, no scale)
Widget _buildFadeTransition(Animation<double> animation, Widget child) {
  final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
    ),
  );

  return FadeTransition(
    opacity: fadeAnimation,
    child: child,
  );
}

/// Transition type enum for different animation styles
enum TransitionType {
  slideFadeScale, // Default: beautiful combination
  fadeScale,      // For modals and overlays
  slideFade,      // For list navigation
  fade,           // Pure fade only (no slide, no scale)
}

