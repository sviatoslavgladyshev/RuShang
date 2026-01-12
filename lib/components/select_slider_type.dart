import 'package:flutter/material.dart';
import 'package:shop/l10n/app_localizations.dart';
import '../../../constants.dart';
import '../../models/publish_mode.dart';
import 'text_styles.dart';

class SelectTypeSlider extends StatelessWidget {
    final PublishMode selectedMode;
    final ValueChanged<PublishMode> onChanged;

    const SelectTypeSlider({
        Key? key,
        required this.selectedMode,
        required this.onChanged,
    }) : super(key: key);

    @override
    Widget build(BuildContext context) {
        final l10n = AppLocalizations.of(context)!;
        return LayoutBuilder(
        builder: (context, constraints) {
            final halfWidth = (constraints.maxWidth) / 2;
            final double padding = 2.0;
            final double indicatorWidth = (constraints.maxWidth / 2) - (padding * 2);

            return GestureDetector(
                onHorizontalDragEnd: (details) {
                    if (details.primaryVelocity != null) {
                        if (details.primaryVelocity! > 0) {
                            onChanged(PublishMode.service);
                        } else {
                            onChanged(PublishMode.request);
                        }
                    }
                },
                child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                            color: greyColor.withOpacity(0.5),
                            width: 1,
                        ),
                        boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                            ),
                        ],
                    ),
                    child: Stack(
                        children: [
                            AnimatedAlign(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOutCubic,
                                alignment: selectedMode == PublishMode.service
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: Container(
                                    margin: EdgeInsets.symmetric(vertical: padding, horizontal: padding),
                                    width: indicatorWidth,
                                    decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(50),
                                        border: Border.all(
                                            color: greyColor.withOpacity(0.5),
                                            width: 1.0,
                                         ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => onChanged(PublishMode.service),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          bottomLeft: Radius.circular(12),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: defaultPadding * 0.5),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.local_offer,
                                size: 18,
                                color: selectedMode == PublishMode.service
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                              ),
                              const SizedBox(width: defaultPadding * 0.4),
                              Flexible(
                                child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: AppTextStyles.fieldLabel(
                                    context,
                                    weight: selectedMode == PublishMode.service ? FontWeight.w700 : FontWeight.w600,
                                    color: selectedMode == PublishMode.service
                                        ? null
                                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                  child: Text(
                                    l10n.service,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => onChanged(PublishMode.request),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(18),
                          bottomRight: Radius.circular(18),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: defaultPadding * 0.5),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.request_quote,
                                size: 18,
                                color: selectedMode == PublishMode.request
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                              ),
                              const SizedBox(width: defaultPadding * 0.4),
                              Flexible(
                                child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: AppTextStyles.fieldLabel(
                                    context,
                                    weight: selectedMode == PublishMode.request ? FontWeight.w700 : FontWeight.w600,
                                    color: selectedMode == PublishMode.request
                                        ? null
                                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                  child: Text(
                                    l10n.request,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
