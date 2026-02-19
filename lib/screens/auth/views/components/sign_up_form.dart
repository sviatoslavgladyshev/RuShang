import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/l10n/app_localizations.dart';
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
  bool? _detectedType;
  Country? _selectedCountry;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final FocusNode _contactFocusNode = FocusNode();
  final GlobalKey _contactFieldKey = GlobalKey();
  static const double _iconSize = 20;

  String? get name => _nameController.text.trim();
  String get contactValue => _contactController.text.trim();
  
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
          AppTextFormField(
            controller: _nameController,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
            onChanged: (_) => _notifyDataChanged(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n?.requiredField;
              }
              return null;
            },
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.name,
            hintText: widget.accountType == null
                ? (l10n?.enterFullName ?? 'Enter full name')
                : widget.accountType == 'individual'
                    ? (l10n?.enterFirstName ?? 'Enter first name')
                    : (l10n?.enterBusinessName ?? 'Enter business name'),
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              child: HugeIcon(
                icon: widget.accountType == 'business'
                    ? HugeIcons.strokeRoundedBriefcase01
                    : HugeIcons.strokeRoundedUserCircle,
                size: _iconSize,
                color: blackColor60,
              ),
            ),
          ),
          const SizedBox(height: defaultPadding * 0.75),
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
                        _notifyDataChanged();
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
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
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
        ],
      ),
    );
  }
}
