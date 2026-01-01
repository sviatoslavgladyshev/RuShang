import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:shop/l10n/app_localizations.dart';

// Business images for Russian community in Shanghai
const productDemoImg1 = "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80"; // Restaurant
const productDemoImg2 = "https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80"; // Restaurant interior
const productDemoImg3 = "https://images.unsplash.com/photo-1514933651103-005eec06c04b?w=800&q=80"; // Restaurant food
const productDemoImg4 = "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800&q=80"; // Entertainment/Club
const productDemoImg5 = "https://images.unsplash.com/photo-1560253023-3ec5d502959f?w=800&q=80"; // Services/Office
const productDemoImg6 = "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80"; // Shop/Store

// End For demo

const grandisExtendedFont = "Grandis Extended";

// On color 80, 60.... those means opacity

const Color primaryColor = Color(0xFF7B61FF);

const MaterialColor primaryMaterialColor =
    MaterialColor(0xFF9581FF, <int, Color>{
  50: Color(0xFFEFECFF),
  100: Color(0xFFD7D0FF),
  200: Color(0xFFBDB0FF),
  300: Color(0xFFA390FF),
  400: Color(0xFF8F79FF),
  500: Color(0xFF7B61FF),
  600: Color(0xFF7359FF),
  700: Color(0xFF684FFF),
  800: Color(0xFF5E45FF),
  900: Color(0xFF6C56DD),
});

const Color blackColor = Color(0xFF16161E);
const Color blackColor80 = Color(0xFF45454B);
const Color blackColor60 = Color(0xFF737378);
const Color blackColor40 = Color(0xFFA2A2A5);
const Color blackColor20 = Color(0xFFD0D0D2);
const Color blackColor10 = Color(0xFFE8E8E9);
const Color blackColor5 = Color(0xFFF3F3F4);

const Color whiteColor = Colors.white;
const Color whileColor80 = Color(0xFFCCCCCC);
const Color whileColor60 = Color(0xFF999999);
const Color whileColor40 = Color(0xFF666666);
const Color whileColor20 = Color(0xFF333333);
const Color whileColor10 = Color(0xFF191919);
const Color whileColor5 = Color(0xFF0D0D0D);

const Color greyColor = Color(0xFFB8B5C3);
const Color lightGreyColor = Color(0xFFF8F8F9);
const Color darkGreyColor = Color(0xFF1C1C25);
// const Color greyColor80 = Color(0xFFC6C4CF);
// const Color greyColor60 = Color(0xFFD4D3DB);
// const Color greyColor40 = Color(0xFFE3E1E7);
// const Color greyColor20 = Color(0xFFF1F0F3);
// const Color greyColor10 = Color(0xFFF8F8F9);
// const Color greyColor5 = Color(0xFFFBFBFC);

const Color purpleColor = Color(0xFF7B61FF);
const Color successColor = Color(0xFF2ED573);
const Color warningColor = Color(0xFFFFBE21);
const Color errorColor = Color(0xFFEA5B5B);

const double defaultPadding = 16.0;
const double defaultBorderRadious = 12.0;
const Duration defaultDuration = Duration(milliseconds: 300);

String? Function(String?) passwordValidator(BuildContext context) {
  return (String? value) {
    final l10n = AppLocalizations.of(context);
    if (value == null || value.isEmpty) {
      return l10n?.requiredField ?? 'Required field';
    }
    if (value.length < 8) {
      return l10n?.minimumCharacters ?? 'Minimum 8 characters';
    }
    if (!RegExp(r'(?=.*[a-zA-Z])').hasMatch(value)) {
      return l10n?.passwordRequirements ?? 'Must contain letters, numbers and special symbols';
    }
    if (!RegExp(r'(?=.*[0-9])').hasMatch(value)) {
      return l10n?.passwordRequirements ?? 'Must contain letters, numbers and special symbols';
    }
    if (!RegExp(r'(?=.*?[#?!@$%^&*-])').hasMatch(value)) {
      return l10n?.passwordRequirements ?? 'Must contain letters, numbers and special symbols';
    }
    return null;
  };
}

MultiValidator emaildValidator(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return MultiValidator([
    RequiredValidator(errorText: l10n?.requiredField ?? 'Required field'),
    EmailValidator(errorText: l10n?.invalidEmail ?? "Invalid email"),
  ]);
}

String? Function(String?) phoneValidator(BuildContext context) {
  return (String? value) {
    final l10n = AppLocalizations.of(context);
    if (value == null || value.isEmpty) {
      return l10n?.requiredField ?? 'Required field';
    }
    // Basic phone validation - at least 7 digits
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length < 7) {
      return l10n?.invalidPhoneNumber ?? 'Invalid phone number';
    }
    return null;
  };
}

const pasNotMatchErrorText = "пароли не совпадают";
