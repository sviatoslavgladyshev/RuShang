import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:expandly/l10n/app_localizations.dart';

class SearchForm extends StatelessWidget {
  const SearchForm({
    super.key,
    this.controller,
    this.formKey,
    this.isEnabled = true,
    this.hintText,
    this.onSaved,
    this.validator,
    this.onChanged,
    this.onTabFilter,
    this.onFieldSubmitted,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final GlobalKey<FormState>? formKey;
  final bool isEnabled;
  final String? hintText;
  final ValueChanged<String?>? onSaved, onChanged, onFieldSubmitted;
  final FormFieldValidator<String>? validator;
  final VoidCallback? onTabFilter;
  final Widget? trailing;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Form(
      child: AppTextFormField(
        controller: controller,
        autofocus: autofocus,
        focusNode: focusNode,
        enabled: isEnabled,
        onChanged: onChanged,
        onSaved: onSaved,
        onFieldSubmitted: onFieldSubmitted,
        validator: validator,
        textInputAction: TextInputAction.search,
        hintText: hintText ??
            AppLocalizations.of(context)?.findPlace ??
            "Find something...",
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: SvgPicture.asset(
            "assets/icons/Search.svg",
            height: 24,
            colorFilter: ColorFilter.mode(
              Theme.of(context).iconTheme.color!.withValues(alpha: 0.3),
              BlendMode.srcIn,
            ),
          ),
        ),
        suffixIcon: trailing ??
            (onTabFilter != null
                ? SizedBox(
                    width: 40,
                    child: Row(
                      children: [
                        const SizedBox(
                          height: 24,
                          child: VerticalDivider(width: 1),
                        ),
                        Expanded(
                          child: AppIconButton(
                            onPressed: onTabFilter,
                            icon: SvgPicture.asset(
                              "assets/icons/Filter.svg",
                              height: 24,
                              colorFilter: ColorFilter.mode(
                                Theme.of(context).iconTheme.color!,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null),
      ),
    );
  }
}
