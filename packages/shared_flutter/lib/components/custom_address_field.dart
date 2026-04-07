import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/constants.dart';
import 'package:shop/services/google_places_service.dart';
import 'text_styles.dart';

class CustomAddressField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<PlacePrediction>? onPlaceSelected;

  const CustomAddressField({
    Key? key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.onChanged,
    this.onPlaceSelected,
  }) : super(key: key);

  @override
  State<CustomAddressField> createState() => _CustomAddressFieldState();
}

class _CustomAddressFieldState extends State<CustomAddressField> {
  final FocusNode _focusNode = FocusNode();
  List<PlacePrediction> _predictions = [];
  bool _isLoading = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {});
  }

  void _onAddressChanged(String value) {
    widget.onChanged?.call(value);

    // Debounce the API call
    _debounceTimer?.cancel();
    if (value.length > 2) {
      _debounceTimer = Timer(const Duration(milliseconds: 300), () {
        _searchPlaces(value);
      });
    } else {
      setState(() {
        _predictions = [];
      });
    }
  }

  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final predictions =
          await GooglePlacesService.getAutocompletePredictions(query);
      setState(() {
        _predictions = predictions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _predictions = [];
        _isLoading = false;
      });
    }
  }

  void _selectPlace(PlacePrediction prediction) {
    widget.controller.text = prediction.description;
    widget.onPlaceSelected?.call(prediction);
    setState(() {
      _predictions = [];
    });
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.fieldLabel(
            context,
            color: widget.errorText != null
                ? Theme.of(context).colorScheme.error
                : null,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: defaultPadding * 0.5),
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.errorText != null
                      ? Theme.of(context)
                          .colorScheme
                          .error
                          .withValues(alpha: 0.5)
                      : greyColor.withValues(alpha: 0.5),
                  width: widget.errorText != null ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  onChanged: _onAddressChanged,
                  cursorColor: Theme.of(context).colorScheme.onSurface,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.4),
                        ),
                    prefixIcon: null,
                    suffixIcon: _isLoading
                        ? Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: AppSpinner(
                              size: 5,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: defaultPadding * 0.875,
                    ),
                  ),
                ),
              ),
            ),
            if (_predictions.isNotEmpty)
              Positioned(
                top: 60, // Position below the input field
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme.of(context)
                            .dividerColor
                            .withValues(alpha: 0.2),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _predictions.length,
                        itemBuilder: (context, index) {
                          final prediction = _predictions[index];
                          return GestureDetector(
                            onTap: () => _selectPlace(prediction),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding,
                                vertical: defaultPadding * 0.75,
                              ),
                              decoration: BoxDecoration(
                                border: index < _predictions.length - 1
                                    ? Border(
                                        bottom: BorderSide(
                                          color: Theme.of(context)
                                              .dividerColor
                                              .withValues(alpha: 0.1),
                                        ),
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 20,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary
                                        .withValues(alpha: 0.7),
                                  ),
                                  const SizedBox(width: defaultPadding * 0.75),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          prediction.mainText,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                        if (prediction.secondaryText.isNotEmpty)
                                          Text(
                                            prediction.secondaryText,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                      .withValues(alpha: 0.6),
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: defaultPadding * 0.25),
          Text(
            widget.errorText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }
}
