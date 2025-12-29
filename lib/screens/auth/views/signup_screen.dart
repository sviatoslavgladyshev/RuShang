import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/auth/views/components/sign_up_form.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/account_type_manager.dart';

import '../../../constants.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _agreeToTerms = false;
  String? _accountType; // 'individual' or 'business'
  bool _hasAttemptedSubmit = false; // Track if user tried to submit

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset(
              "assets/images/signUp_dark.png",
              height: MediaQuery.of(context).size.height * 0.35,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.letsGetStarted,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    AppLocalizations.of(context)!.signUpDescription,
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                    AppLocalizations.of(context)!.accountType,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _accountType = 'individual';
                              });
                            },
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding,
                                vertical: defaultPadding * 1.25,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _accountType == 'individual'
                                      ? primaryColor
                                      : blackColor20,
                                  width: _accountType == 'individual' ? 2 : 1.5,
                                ),
                                borderRadius: BorderRadius.circular(defaultBorderRadious),
                                color: _accountType == 'individual'
                                    ? primaryColor.withOpacity(0.08)
                                    : Colors.transparent,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_outline,
                                    color: _accountType == 'individual'
                                        ? primaryColor
                                        : blackColor60,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                Text(
                                  AppLocalizations.of(context)!.individual,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: _accountType == 'individual'
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: _accountType == 'individual'
                                          ? primaryColor
                                          : blackColor80,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _accountType = 'business';
                              });
                            },
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding,
                                vertical: defaultPadding * 1.25,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _accountType == 'business'
                                      ? primaryColor
                                      : blackColor20,
                                  width: _accountType == 'business' ? 2 : 1.5,
                                ),
                                borderRadius: BorderRadius.circular(defaultBorderRadious),
                                color: _accountType == 'business'
                                    ? primaryColor.withOpacity(0.08)
                                    : Colors.transparent,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.business_outlined,
                                    color: _accountType == 'business'
                                        ? primaryColor
                                        : blackColor60,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                Text(
                                  AppLocalizations.of(context)!.business,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: _accountType == 'business'
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: _accountType == 'business'
                                          ? primaryColor
                                          : blackColor80,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding),
                  SignUpForm(
                    formKey: _formKey,
                    shouldValidate: _hasAttemptedSubmit,
                  ),
                  const SizedBox(height: defaultPadding),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        onChanged: (value) {
                          setState(() {
                            _agreeToTerms = value ?? false;
                          });
                        },
                        value: _agreeToTerms,
                      ),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: AppLocalizations.of(context)!.agreeWith + " ",
                            children: [
                              TextSpan(
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Navigator.pushNamed(
                                        context, termsOfServicesScreenRoute);
                                  },
                                text: AppLocalizations.of(context)!.termsOfService + " ",
                                style: const TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context)!.privacyPolicy,
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                  if (!_agreeToTerms && _formKey.currentState?.validate() == true)
                    Padding(
                      padding: const EdgeInsets.only(top: defaultPadding / 2),
                      child: Text(
                        AppLocalizations.of(context)!.agreeToTermsError,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                  ),
                  const SizedBox(height: defaultPadding * 2),
                  ElevatedButton(
                    onPressed: () {
                      if (_accountType == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppLocalizations.of(context)!.selectAccountType),
                            backgroundColor: Theme.of(context).colorScheme.error,
                          ),
                        );
                        return;
                      }
                      
                      // Set shouldValidate to true to enable validation
                      setState(() {
                        _hasAttemptedSubmit = true;
                      });
                      
                      // Small delay to allow form to rebuild with new autovalidateMode
                      Future.microtask(() {
                        if (_formKey.currentState!.validate()) {
                          if (!_agreeToTerms) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!.agreeToTermsError,
                                ),
                                backgroundColor: Theme.of(context).colorScheme.error,
                              ),
                            );
                            return;
                          }
                          // Save account type
                          AccountTypeManager.setAccountType(_accountType);
                          Navigator.pushNamed(context, entryPointScreenRoute);
                        }
                      });
                    },
                    child: Text(AppLocalizations.of(context)!.continueButton),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(AppLocalizations.of(context)!.haveAccount),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, logInScreenRoute);
                        },
                        child: Text(AppLocalizations.of(context)!.login),
                      )
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
