import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/utils/phone_formatter.dart';
import 'package:shop/route/route_constants.dart';

import '../../../../constants.dart';

class LogInForm extends StatefulWidget {
  const LogInForm({
    super.key,
    required this.formKey,
    this.onDataChanged,
  });

  final GlobalKey<FormState> formKey;
  final void Function({required String contact, required String password, required bool isEmail})? onDataChanged;

  @override
  State<LogInForm> createState() => _LogInFormState();
}

class _LogInFormState extends State<LogInForm> {
  bool? _detectedType;
  Country? _selectedCountry;
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _contactFocusNode = FocusNode();
  final GlobalKey _contactFieldKey = GlobalKey();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  static const double _iconSize = 20;

  String get contactValue => _contactController.text.trim();
  
  TextEditingController get passwordController => _passwordController;
  Country? get selectedCountry => _selectedCountry;
  bool isEmailAuth() => _isEmailAuth();
  
  int _calculateCursorPosition(String formatted, int digitsBeforeCursor) {
    int digitCount = 0;
    for (int i = 0; i < formatted.length; i++) {
      if (RegExp(r'\d').hasMatch(formatted[i])) {
        digitCount++;
        if (digitCount >= digitsBeforeCursor) {
          return i + 1;
        }
      }
    }
    return formatted.length;
  }
  
  bool _isEmailAuth() {
    if (_detectedType != null) return _detectedType!;
    final value = contactValue;
    if (value.isEmpty) return true;
    if (value.contains('@')) return true;
    if (value.startsWith('+') || RegExp(r'^\d').hasMatch(value)) {
      return false;
    }
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length >= 7) return false;
    return true;
  }

  void _detectInputType(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _detectedType = null;
      });
      return;
    }
    
    if (trimmed.contains('@')) {
      if (_detectedType != true) {
        setState(() {
          _detectedType = true;
        });
      }
      return;
    }
    
    if (trimmed.startsWith('+') || RegExp(r'^\d').hasMatch(trimmed)) {
      if (_detectedType != false) {
        final hadFocus = _contactFocusNode.hasFocus;
        final selection = _contactController.selection;
        setState(() {
          _detectedType = false;
          if (_selectedCountry == null) {
            _selectedCountry = Country(name: 'China', code: 'CN', dialCode: '+86');
          }
        });
        if (hadFocus) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _contactFocusNode.requestFocus();
            if (selection.isValid) {
              _contactController.selection = selection;
            }
          });
        }
      }
      return;
    }
    
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length >= 7) {
      if (_detectedType != false) {
        final hadFocus = _contactFocusNode.hasFocus;
        final selection = _contactController.selection;
        setState(() {
          _detectedType = false;
          if (_selectedCountry == null) {
            _selectedCountry = Country(name: 'China', code: 'CN', dialCode: '+86');
          }
        });
        if (hadFocus) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _contactFocusNode.requestFocus();
            if (selection.isValid) {
              _contactController.selection = selection;
            }
          });
        }
      }
      return;
    }
    
    if (_detectedType == null) {
      setState(() {
        _detectedType = true;
      });
    }
  }

  @override
  void dispose() {
    _contactController.dispose();
    _passwordController.dispose();
    _contactFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Form(
      key: widget.formKey,
      autovalidateMode: AutovalidateMode.disabled,
      child: Column(
        children: [
          Row(
            children: [
              if (!_isEmailAuth()) ...[
                SizedBox(
                  width: 75,
                  height: 56,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: CustomCountryPicker(
                      initialCountryCode: 'CN',
                      onCountrySelected: (country) {
                        setState(() {
                          _selectedCountry = country;
                        });
                        if (!_isEmailAuth() && _contactController.text.isNotEmpty) {
                          final unformatted = PhoneFormatter.unformatPhoneNumber(_contactController.text);
                          final formatted = PhoneFormatter.formatPhoneNumber(unformatted, country);
                          _contactController.value = TextEditingValue(
                            text: formatted,
                            selection: TextSelection.collapsed(offset: formatted.length),
                          );
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: 1,
                child: AppTextFormField(
                  key: _contactFieldKey,
                  controller: _contactController,
                  focusNode: _contactFocusNode,
                  inputFormatters: _isEmailAuth() ? null : [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    _detectInputType(value);
                    if (!_isEmailAuth() && _selectedCountry != null) {
                      final formatted = PhoneFormatter.formatPhoneNumber(value, _selectedCountry);
                      if (formatted != value) {
                        final cursorPosition = _contactController.selection.baseOffset;
                        final digitsBeforeCursor = value.substring(0, cursorPosition.clamp(0, value.length)).length;
                        final newCursorPosition = _calculateCursorPosition(formatted, digitsBeforeCursor);
                        
                        _contactController.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(
                            offset: newCursorPosition,
                          ),
                        );
                      }
                    }
                    widget.onDataChanged?.call(
                      contact: _contactController.text.trim(),
                      password: _passwordController.text,
                      isEmail: _isEmailAuth(),
                    );
                  },
                  validator: (value) {
                    final isEmail = _isEmailAuth();
                    if (value == null || value.isEmpty) {
                      return l10n?.requiredField ?? 'Required field';
                    }
                    if (isEmail) {
                      return emaildValidator(context)(value);
                    } else {
                      final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
                      if (digitsOnly.length < 7) {
                        return l10n?.invalidPhoneNumber ?? 'Invalid phone number';
                      }
                    }
                    return null;
                  },
                  textInputAction: TextInputAction.next,
                  keyboardType: _isEmailAuth() ? TextInputType.emailAddress : TextInputType.phone,
                  hintText: _isEmailAuth()
                      ? (l10n?.emailOrPhone ?? 'Email or Phone')
                      : (l10n?.enterPhoneNumber ?? 'Phone number'),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    child: Icon(
                      _isEmailAuth() ? Icons.email_outlined : Icons.phone_outlined,
                      size: _iconSize,
                      color: blackColor60,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding),
          AppTextFormField(
            key: const ValueKey('password_field'),
            controller: _passwordController,
            validator: passwordValidator(context),
            obscureText: _obscurePassword,
            onChanged: (value) {
              widget.onDataChanged?.call(
                contact: _contactController.text.trim(),
                password: value,
                isEmail: _isEmailAuth(),
              );
            },
            hintText: l10n?.password ?? 'Password',
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              child: Icon(
                Icons.lock_outline,
                size: _iconSize,
                color: blackColor60,
              ),
            ),
            suffixIcon: GestureDetector(
              onTap: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                child: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                  color: blackColor60,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.max,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  ShadCheckbox(
                    value: _rememberMe,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                  ),
                  Text(
                    l10n?.rememberMe ?? 'Remember me',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, passwordRecoveryScreenRoute);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    l10n?.forgotPassword ?? 'Forgot password?',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
