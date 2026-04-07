import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/app/product_context.dart';
import 'package:shop/components/custom_loader.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/auth_service.dart';
import 'package:shop/services/notification_service.dart';
import 'package:shop/services/presence_service.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/utils/account_type_manager.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final onboardingCompleted =
          prefs.getBool(ProductContext.onboardingCompletedKey) ?? false;

      if (!onboardingCompleted) {
        _navigate(appOnboardingScreenRoute);
        return;
      }

      final loggedIn = await AuthService.isLoggedIn();
      if (!loggedIn) {
        AccountTypeManager.setAccountType(null);
        _navigate(onboardingScreenRoute);
        return;
      }

      final hasUserProfile = await UserService.currentUserDocumentExists();
      if (!hasUserProfile) {
        AccountTypeManager.setAccountType(null);
        _navigate(signUpScreenRoute);
        return;
      }

      final userData = await UserService.getUserData();
      if (userData == null) {
        await _signOutToOnboarding();
        return;
      }

      final accountType = userData['accountType'] as String?;
      if (accountType != ProductContext.expectedAccountType) {
        await _signOutToOnboarding();
        return;
      }

      AccountTypeManager.setAccountType(accountType);

      await PresenceService.initialize();
      await NotificationService.initialize();

      _navigate(entryPointScreenRoute);
    } catch (_) {
      await _signOutToOnboarding();
    }
  }

  Future<void> _signOutToOnboarding() async {
    AccountTypeManager.setAccountType(null);
    PresenceService.dispose();
    await AuthService.signOut();
    _navigate(onboardingScreenRoute);
  }

  void _navigate(String routeName) {
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      body: CustomLoader(),
    );
  }
}
