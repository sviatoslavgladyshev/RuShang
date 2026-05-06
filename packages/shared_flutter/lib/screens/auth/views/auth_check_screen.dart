import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/components/custom_loader.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/auth_api_service.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/notification_service.dart';
import 'package:expandly/services/presence_service.dart';
import 'package:expandly/utils/account_type_manager.dart';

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

      final session = await AuthService.resolveSession(
        expectedAccountType: ProductContext.expectedAccountType,
      );

      if (!session.isAuthenticated) {
        AccountTypeManager.setAccountType(null);
        _navigate(logInScreenRoute);
        return;
      }

      if (session.state == AuthResolutionState.missingProfile) {
        if (ProductContext.isClientApp) {
          final registered =
              await AuthApiService.registerCurrentIndividualFromAuthProfile();
          if (!registered) {
            await _signOutToOnboarding();
            return;
          }

          final resolvedSession = await AuthService.resolveSession(
            expectedAccountType: ProductContext.expectedAccountType,
          );
          if (!resolvedSession.isAuthenticated ||
              resolvedSession.state != AuthResolutionState.ready) {
            await _signOutToOnboarding();
            return;
          }

          AccountTypeManager.setAccountType(resolvedSession.accountType);
          await PresenceService.initialize();
          await NotificationService.initialize();
          _navigate(entryPointScreenRoute);
          return;
        }

        _navigate(signUpScreenRoute);
        return;
      }

      if (session.state == AuthResolutionState.wrongProductAccountType) {
        await _signOutToOnboarding();
        return;
      }

      AccountTypeManager.setAccountType(session.accountType);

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
    _navigate(logInScreenRoute);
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
