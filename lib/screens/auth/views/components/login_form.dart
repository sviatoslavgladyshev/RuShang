import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/components/custom_country_picker.dart';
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
  bool? _detectedType; // null = not detected yet, true = email, false = phone
  Country? _selectedCountry;
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _contactFocusNode = FocusNode();
  final GlobalKey _contactFieldKey = GlobalKey();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  String get contactValue => _contactController.text.trim();
  
  // Expose these for login screen to access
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
    if (value.isEmpty) return true; // Default to email
    // Check if it contains @ symbol (email indicator)
    if (value.contains('@')) return true;
    // Check if starts with + or digit (phone indicator) - detect immediately
    if (value.startsWith('+') || RegExp(r'^\d').hasMatch(value)) {
      return false;
    }
    // Check if it's mostly digits (phone indicator)
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length >= 7) return false;
    // Default to email if ambiguous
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
    
    // If contains @, it's definitely email
    if (trimmed.contains('@')) {
      if (_detectedType != true) {
        setState(() {
          _detectedType = true;
        });
      }
      return;
    }
    
    // If starts with + or digit, immediately detect as phone to show country picker
    if (trimmed.startsWith('+') || RegExp(r'^\d').hasMatch(trimmed)) {
      if (_detectedType != false) {
        final hadFocus = _contactFocusNode.hasFocus;
        final selection = _contactController.selection;
        setState(() {
          _detectedType = false;
          // Set default country if none selected
          if (_selectedCountry == null) {
            _selectedCountry = Country(name: 'China', code: 'CN', dialCode: '+86');
          }
        });
        // Restore focus and selection after rebuild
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
    
    // If it's mostly digits (at least 7 digits), it's likely phone
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length >= 7) {
      if (_detectedType != false) {
        final hadFocus = _contactFocusNode.hasFocus;
        final selection = _contactController.selection;
        setState(() {
          _detectedType = false;
          // Set default country if none selected
          if (_selectedCountry == null) {
            _selectedCountry = Country(name: 'China', code: 'CN', dialCode: '+86');
          }
        });
        // Restore focus and selection after rebuild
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
    
    // If ambiguous and we haven't detected yet, default to email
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
          // Universal Email or Phone field (auto-detected)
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
                        // Reformat phone number when country changes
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
                child: TextFormField(
                  key: _contactFieldKey,
                  controller: _contactController,
                  focusNode: _contactFocusNode,
                  inputFormatters: _isEmailAuth() ? null : [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    _detectInputType(value);
                    // Format phone number if it's a phone input
                    if (!_isEmailAuth() && _selectedCountry != null) {
                      // value is already digits only due to FilteringTextInputFormatter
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
                    // Notify parent of data change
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
                  decoration: InputDecoration(
                    hintText: _isEmailAuth() 
                        ? (l10n?.emailOrPhone ?? 'Email or Phone')
                        : (l10n?.enterPhoneNumber ?? 'Phone number'),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                      borderSide: BorderSide(
                        color: Theme.of(context).dividerColor.withOpacity(0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                      borderSide: BorderSide(
                        color: Theme.of(context).dividerColor.withOpacity(0.3),
                      ),
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: defaultPadding * 0.75),
                      child: SvgPicture.asset(
                        _isEmailAuth() ? "assets/icons/Message.svg" : "assets/icons/Call.svg",
                        height: 24,
                        width: 24,
                        colorFilter: ColorFilter.mode(
                          Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .color!
                              .withOpacity(0.3),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding),
          // Password field
          TextFormField(
            key: const ValueKey('password_field'),
            controller: _passwordController,
            validator: passwordValidator(context),
            obscureText: _obscurePassword,
            onChanged: (value) {
              // Notify parent of data change
              widget.onDataChanged?.call(
                contact: _contactController.text.trim(),
                password: value,
                isEmail: _isEmailAuth(),
              );
            },
            decoration: InputDecoration(
              hintText: l10n?.password,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(defaultBorderRadious),
                borderSide: BorderSide(
                  color: Theme.of(context).dividerColor.withOpacity(0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(defaultBorderRadious),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(defaultBorderRadious),
                borderSide: BorderSide(
                  color: Theme.of(context).dividerColor.withOpacity(0.3),
                ),
              ),
              prefixIcon: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: defaultPadding * 0.75),
                child: SvgPicture.asset(
                  "assets/icons/Lock.svg",
                  height: 24,
                  width: 24,
                  colorFilter: ColorFilter.mode(
                      Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color!
                          .withOpacity(0.3),
                      BlendMode.srcIn),
                ),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: defaultPadding / 2),
          // Remember me and Forgot password row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  Text(
                    l10n?.rememberMe ?? 'Remember me',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, passwordRecoveryScreenRoute);
                },
                child: Text(
                  l10n?.forgotPassword ?? 'Forgot password?',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
