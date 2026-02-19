import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shop/components/custom_loader.dart';
import 'package:shop/components/custom_ui.dart';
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
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final appOnboardingCompleted = prefs.getBool('app_onboarding_completed') ?? false;

    // TEMPORARILY FORCE SHOW ONBOARDING FOR DESIGN WORK
    // if (!appOnboardingCompleted) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, appOnboardingScreenRoute);
      }
    // } else {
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
  }

  Future<void> _verifyUserExists(String userId) async {
    try {
      final currentId = await AuthService.currentUserId();
      if (currentId == null || currentId != userId) {
        print('⚠️ User $userId not authenticated locally - signing out');
        await _handleUserDeleted();
        return;
      }

      final userData = await UserService.getUserData();
      if (userData == null) {
        print('⚠️ User $userId not found on backend - signing out');
        await _handleUserDeleted();
      }
    } catch (e) {
      print('Error verifying user exists: $e');
      await _handleUserDeleted();
    }
  }

  Future<void> _handleUserDeleted() async {
    try {
      AccountTypeManager.setAccountType(null);
      
      await AuthService.signOut();
      
      if (mounted) {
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
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (!mounted) return;

    final loggedIn = await AuthService.isLoggedIn();
    if (loggedIn) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, entryPointScreenRoute);
      }
    } else {
      if (mounted) {
        Navigator.pushReplacementNamed(context, onbordingScreenRoute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      body: CustomLoader(),
    );
  }
}
