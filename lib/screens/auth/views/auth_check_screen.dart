import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/components/custom_loader.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/utils/account_type_manager.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  StreamSubscription<User?>? _authStateSubscription;

  @override
  void initState() {
    super.initState();
    _setupAuthListener();
    _checkAuthStatus();
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }

  void _setupAuthListener() {
    // Listen for auth state changes (including user deletion)
    _authStateSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      
      if (user == null) {
        // User was deleted or signed out
        print('⚠️ User authentication state changed - user is null');
        _handleUserDeleted();
      } else {
        // Verify user still exists in Firestore
        _verifyUserExists(user.uid);
      }
    });
  }

  Future<void> _verifyUserExists(String userId) async {
    try {
      final userData = await UserService.getUserData();
      if (userData == null) {
        // User doesn't exist in Firestore - sign them out
        print('⚠️ User $userId not found in Firestore - signing out');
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
      
      // Sign out from Firebase Auth
      await FirebaseAuth.instance.signOut();
      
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

    final user = FirebaseAuth.instance.currentUser;
    
    if (user != null) {
      // Verify user exists in Firestore
      try {
        final userData = await UserService.getUserData();
        if (userData == null) {
          // User doesn't exist in Firestore - they were deleted
          print('⚠️ User ${user.uid} not found in Firestore');
          await _handleUserDeleted();
          return;
        }
        
        // Load account type from Firebase
        final accountType = userData['accountType'] as String?;
        if (accountType != null) {
          AccountTypeManager.setAccountType(accountType);
        }
      } catch (e) {
        print('Error loading user data: $e');
        // If we can't load user data, sign out
        await _handleUserDeleted();
        return;
      }
      
      // User is authenticated and exists, navigate to dashboard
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

