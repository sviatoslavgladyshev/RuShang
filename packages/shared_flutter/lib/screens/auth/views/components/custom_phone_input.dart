import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/components/custom_ui.dart';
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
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
        Expanded(
          child: SizedBox(
            height: 44,
            child: AppTextFormField(
              controller: _controller,
              validator: widget.validator,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: _inputFormatters,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              hintText: widget.hintText ?? l10n?.enterPhoneNumber,
              contentPadding: const EdgeInsets.fromLTRB(
                8,
                defaultPadding * 0.45,
                defaultPadding,
                defaultPadding * 0.45,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
