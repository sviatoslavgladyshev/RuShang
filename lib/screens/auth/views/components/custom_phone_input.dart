import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/utils/phone_formatter.dart';

class CustomPhoneInput extends StatefulWidget {
  final String? initialCountryCode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<Country>? onCountryChanged;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final String? hintText;

  const CustomPhoneInput({
    super.key,
    this.initialCountryCode,
    this.onChanged,
    this.onCountryChanged,
    this.validator,
    this.controller,
    this.hintText,
  });

  @override
  State<CustomPhoneInput> createState() => _CustomPhoneInputState();
}

class _CustomPhoneInputState extends State<CustomPhoneInput> {
  late TextEditingController _controller;
  Country? _selectedCountry;
  late List<TextInputFormatter> _inputFormatters;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(() {
      widget.onChanged?.call(_controller.text);
    });
    _inputFormatters = [
      FilteringTextInputFormatter.digitsOnly,
      PhoneInputFormatter(countryCode: _selectedCountry?.code),
    ];
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  void _updateFormatters() {
    setState(() {
      _inputFormatters = [
        FilteringTextInputFormatter.digitsOnly,
        PhoneInputFormatter(countryCode: _selectedCountry?.code),
      ];
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Country code picker outside the field
        SizedBox(
          height: 44, // Reduced to better match text inputs
          child: CustomCountryPicker(
            initialCountryCode: widget.initialCountryCode,
            onCountrySelected: (country) {
              setState(() {
                _selectedCountry = country;
              });
              _updateFormatters();
              widget.onCountryChanged?.call(country);
            },
          ),
        ),
        const SizedBox(width: 8),
        // Phone number input field
        Expanded(
          child: SizedBox(
            height: 44, // Match country picker height
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _focusNode.hasFocus
                      ? Theme.of(context).colorScheme.secondary
                      : greyColor.withOpacity(0.5),
                  width: _focusNode.hasFocus ? 2 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: TextFormField(
                  focusNode: _focusNode,
                  cursorColor: Colors.black,
                  controller: _controller,
                  validator: widget.validator,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: _inputFormatters,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                  decoration: InputDecoration(
                    hintText: widget.hintText ?? l10n?.enterPhoneNumber,
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                        ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: defaultPadding * 0.15,
                        horizontal: 4,
                      ),
                      child: SvgPicture.asset(
                        "assets/icons/Call.svg",
                        height: 16,
                        width: 16,
                        colorFilter: ColorFilter.mode(
                          Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.7),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.fromLTRB(
                      8,
                      defaultPadding * 0.45,
                      defaultPadding,
                      defaultPadding * 0.45,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

