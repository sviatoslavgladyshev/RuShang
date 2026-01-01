import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/auth/views/components/custom_phone_input.dart';
import 'package:shop/utils/phone_formatter.dart';

import '../../../../constants.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({
    super.key,
    required this.formKey,
    this.shouldValidate = false,
    this.accountType,
    this.onDataChanged,
  });

  final GlobalKey<FormState> formKey;
  final bool shouldValidate;
  final String? accountType;
  final Function({
    required String name,
    required bool isEmail,
    String? email,
    String? phone,
    String? countryCode,
    String? fullPhoneNumber,
  })? onDataChanged;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  bool? _detectedType; // null = not detected yet, true = email, false = phone
  Country? _selectedCountry;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final FocusNode _contactFocusNode = FocusNode();
  final GlobalKey _contactFieldKey = GlobalKey();

  String? get name => _nameController.text.trim();
  String get contactValue => _contactController.text.trim();
  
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
  
  String? get email => _isEmailAuth() ? contactValue : null;
  String? get phone => !_isEmailAuth() ? PhoneFormatter.unformatPhoneNumber(contactValue) : null;
  String? get countryCode => _selectedCountry?.dialCode;
  String? get fullPhoneNumber => !_isEmailAuth() && _selectedCountry != null && phone != null && phone!.isNotEmpty
      ? '${_selectedCountry!.dialCode}$phone'
      : null;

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

  void _notifyDataChanged() {
    final isEmail = _isEmailAuth();
    widget.onDataChanged?.call(
      name: name ?? '',
      isEmail: isEmail,
      email: email,
      phone: phone,
      countryCode: countryCode,
      fullPhoneNumber: fullPhoneNumber,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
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
          // Name field based on account type
          TextFormField(
            controller: _nameController,
            onChanged: (_) => _notifyDataChanged(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n?.requiredField;
              }
              return null;
            },
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.name,
            decoration: InputDecoration(
              hintText: widget.accountType == null
                  ? l10n?.enterFullName
                  : widget.accountType == 'individual'
                      ? l10n?.enterFirstName
                      : l10n?.enterBusinessName,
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
                child: widget.accountType == 'business'
                    ? Icon(
                        Icons.business_outlined,
                        size: 24,
                        color: Theme.of(context)
                            .textTheme
                            .bodyLarge!
                            .color!
                            .withOpacity(0.3),
                      )
                    : SvgPicture.asset(
                        "assets/icons/Profile.svg",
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
          const SizedBox(height: defaultPadding * 0.75),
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
                        _notifyDataChanged();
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
                    _notifyDataChanged();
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
        ],
      ),
    );
  }
}
