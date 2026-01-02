import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/components/custom_loader.dart';
import 'package:shop/route/route_constants.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Wait a bit to show the loader (better UX)
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    
    if (user != null) {
      // User is authenticated, navigate to dashboard
      Navigator.pushReplacementNamed(context, entryPointScreenRoute);
    } else {
      // User is not authenticated, navigate to onboarding
      Navigator.pushReplacementNamed(context, onbordingScreenRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: CustomLoader(),
    );
  }
}

