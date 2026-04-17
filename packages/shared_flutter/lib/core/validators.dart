import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:expandly/l10n/app_localizations.dart';

class AppValidators {
  AppValidators._();

  static String? Function(String?) password(BuildContext context) {
    return (String? value) {
      final l10n = AppLocalizations.of(context);
      if (value == null || value.isEmpty) {
        return l10n?.requiredField ?? 'Required field';
      }
      if (value.length < 8) {
        return l10n?.minimumCharacters ?? 'Minimum 8 characters';
      }
      if (!RegExp(r'(?=.*[a-zA-Z])').hasMatch(value)) {
        return l10n?.passwordRequirements ??
            'Must contain letters, numbers and special symbols';
      }
      if (!RegExp(r'(?=.*[0-9])').hasMatch(value)) {
        return l10n?.passwordRequirements ??
            'Must contain letters, numbers and special symbols';
      }
      if (!RegExp(r'(?=.*?[#?!@$%^&*-])').hasMatch(value)) {
        return l10n?.passwordRequirements ??
            'Must contain letters, numbers and special symbols';
      }
      return null;
    };
  }

  static MultiValidator email(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MultiValidator([
      RequiredValidator(errorText: l10n?.requiredField ?? 'Required field'),
      EmailValidator(errorText: l10n?.invalidEmail ?? "Invalid email"),
    ]);
  }

  static String? Function(String?) phone(BuildContext context) {
    return (String? value) {
      final l10n = AppLocalizations.of(context);
      if (value == null || value.isEmpty) {
        return l10n?.requiredField ?? 'Required field';
      }
      final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
      if (digitsOnly.length < 7) {
        return l10n?.invalidPhoneNumber ?? 'Invalid phone number';
      }
      return null;
    };
  }

  static String? Function(String?) required(BuildContext context) {
    return (String? value) {
      final l10n = AppLocalizations.of(context);
      if (value == null || value.isEmpty) {
        return l10n?.requiredField ?? 'Required field';
      }
      return null;
    };
  }
}

