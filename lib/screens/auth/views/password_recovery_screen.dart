import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';

class PasswordRecoveryScreen extends StatelessWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.forgotPassword),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppLocalizations.of(context)!.passwordRecovery,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: defaultPadding),
              Text(
                AppLocalizations.of(context)!.enterEmailForRecovery,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: defaultPadding * 2),
              TextFormField(
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.emailAddress,
                  hintText: AppLocalizations.of(context)!.enterYourEmail,
                ),
              ),
              const SizedBox(height: defaultPadding),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context)!.send),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
