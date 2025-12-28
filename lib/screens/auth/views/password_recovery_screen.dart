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
                "Восстановление пароля",
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: defaultPadding),
              const Text(
                "Введите ваш email для восстановления пароля",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: defaultPadding * 2),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Email",
                  hintText: "Введите ваш email",
                ),
              ),
              const SizedBox(height: defaultPadding),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Отправить"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
