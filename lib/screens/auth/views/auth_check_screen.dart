import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shop/components/custom_loader.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {

  @override
  void initState() {
    super.initState();
    // Check if onboarding has been completed
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final appOnboardingCompleted = prefs.getBool('app_onboarding_completed') ?? false;

    // TEMPORARILY FORCE SHOW ONBOARDING FOR DESIGN WORK
    // if (!appOnboardingCompleted) {
      // App onboarding not completed, show app onboarding first
      if (mounted) {
        Navigator.pushReplacementNamed(context, appOnboardingScreenRoute);
      }
    // } else {
    //   // App onboarding completed, skip auth and go directly to main app
    //   if (mounted) {
    //     Navigator.pushReplacementNamed(context, entryPointScreenRoute);
    //   }
    // }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _setupAuthListener() {
    // Listen for auth state changes via local AuthService (JWT storage)
    // NOTE: AuthService does not currently expose a stream; this is a placeholder for future refactor.
    // We'll rely on periodic checks / navigation flow instead.
  }

  Future<void> _verifyUserExists(String userId) async {
    try {
      // First check: Verify local JWT identifies the same user
      final currentId = await AuthService.currentUserId();
      if (currentId == null || currentId != userId) {
        print('⚠️ User $userId not authenticated locally - signing out');
        await _handleUserDeleted();
        return;
      }

      // Second check: Verify user exists on backend
      final userData = await UserService.getUserData();
      if (userData == null) {
        print('⚠️ User $userId not found on backend - signing out');
        await _handleUserDeleted();
      }
    } catch (e) {
      print('Error verifying user exists: $e');
      // If we can't verify, sign out to be safe
      await _handleUserDeleted();
    }
  }

  Future<void> _handleUserDeleted() async {
    try {
      // Clear local state
      AccountTypeManager.setAccountType(null);
      
      // Sign out locally
      await AuthService.signOut();
      
      if (mounted) {
        // Navigate to onboarding
        Navigator.pushNamedAndRemoveUntil(
          context,
          onbordingScreenRoute,
          (route) => false,
        );
      }
    } catch (e) {
      print('Error handling user deletion: $e');
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          onbordingScreenRoute,
          (route) => false,
        );
      }
    }
  }

  Future<void> _checkAuthStatus() async {
    // Wait a bit to show the loader (better UX)
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (!mounted) return;

    // Check local JWT-based auth (AuthService)
    final loggedIn = await AuthService.isLoggedIn();
    if (loggedIn) {
      // Optionally verify user exists on backend (skipped in scaffold)
      if (mounted) {
        Navigator.pushReplacementNamed(context, entryPointScreenRoute);
      }
    } else {
      // User is not authenticated, navigate to onboarding
      if (mounted) {
        Navigator.pushReplacementNamed(context, onbordingScreenRoute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: CustomLoader(),
    );
  }
}

