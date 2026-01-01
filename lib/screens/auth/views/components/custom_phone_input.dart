import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';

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

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(() {
      widget.onChanged?.call(_controller.text);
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

    return TextFormField(
      controller: _controller,
      validator: widget.validator,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        hintText: widget.hintText ?? l10n?.enterPhoneNumber,
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(vertical: defaultPadding * 0.75),
          child: SvgPicture.asset(
            "assets/icons/Call.svg",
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
        prefix: Padding(
          padding: const EdgeInsets.only(left: defaultPadding * 0.75, right: defaultPadding * 0.5),
          child: CustomCountryPicker(
            initialCountryCode: widget.initialCountryCode,
            onCountrySelected: (country) {
              setState(() {
                _selectedCountry = country;
              });
              widget.onCountryChanged?.call(country);
            },
          ),
        ),
      ),
    );
  }
}

