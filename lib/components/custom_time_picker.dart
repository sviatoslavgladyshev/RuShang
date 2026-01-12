import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'text_styles.dart';

class CustomTimePicker extends StatefulWidget {
  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay> onChanged;
  final String? errorText;
  final IconData icon;

  const CustomTimePicker({
    super.key,
    required this.label,
    required this.onChanged,
    this.value,
    this.errorText,
    this.icon = Icons.access_time,
  });

  @override
  State<CustomTimePicker> createState() => _CustomTimePickerState();
}

class _CustomTimePickerState extends State<CustomTimePicker> {
  late int _selectedHour;
  late int _selectedMinute;

  @override
  void initState() {
    super.initState();
    _selectedHour = widget.value?.hour ?? TimeOfDay.now().hour;
    _selectedMinute = widget.value?.minute ?? TimeOfDay.now().minute;
  }

  @override
  void didUpdateWidget(CustomTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _selectedHour = widget.value?.hour ?? TimeOfDay.now().hour;
      _selectedMinute = widget.value?.minute ?? TimeOfDay.now().minute;
    }
  }

  String _formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  String _formatDisplay(TimeOfDay tod, bool is12Hour) {
    if (!is12Hour) return _formatTime(tod.hour, tod.minute);
    final hour12 = tod.hour % 12 == 0 ? 12 : tod.hour % 12;
    final period = tod.hour >= 12 ? 'PM' : 'AM';
    return '${hour12.toString().padLeft(2, '0')}:${tod.minute.toString().padLeft(2, '0')} $period';
  }

  String _getTimeDescription(int hour, AppLocalizations l10n) {
    if (hour >= 5 && hour < 12) return l10n.morning;
    if (hour >= 12 && hour < 17) return l10n.afternoon;
    if (hour >= 17 && hour < 21) return l10n.evening;
    return l10n.night;
  }

  void _showCustomTimePicker() {
    _selectedHour = widget.value?.hour ?? TimeOfDay.now().hour;
    _selectedMinute = widget.value?.minute ?? TimeOfDay.now().minute;
    final is12HourLocale = Localizations.localeOf(context).languageCode == 'en';

    // Modal-local copies so user changes don't commit until Done is pressed
    int modalHour = _selectedHour;
    int modalMinute = _selectedMinute;
    int modalPeriod = modalHour >= 12 ? 1 : 0; // 0 = AM, 1 = PM
    if (is12HourLocale) {
      modalHour = modalHour % 12;
      if (modalHour == 0) modalHour = 12;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + defaultPadding * 2,
                  left: defaultPadding * 1.25,
                  right: defaultPadding * 1.25,
                  top: defaultPadding,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle bar
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: defaultPadding * 1.25),
                    
                    // Title with icon
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.schedule_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          l10n.selectTime,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: defaultPadding * 1.5),
                    
                    // Big time display with wheel pickers
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: defaultPadding * 1.5, horizontal: defaultPadding),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                            Theme.of(context).colorScheme.primary.withValues(alpha: 0.03),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Column(
                        children: [
                          // Time period indicator
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getTimeDescription(_selectedHour, l10n),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: defaultPadding),
                          
                          // Main time picker with wheels
                          SizedBox(
                            height: 180,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Hour wheel (12-hour for en, otherwise 0-23)
                                if (is12HourLocale) ...[
                                  Expanded(
                                    flex: 1,
                                    child: _buildTimeWheel(
                                      value: modalHour,
                                      maxValue: 12,
                                      onChanged: (value) {
                                        setModalState(() => modalHour = value);
                                      },
                                      context: context,
                                    ),
                                  ),
                                ] else ...[
                                  Expanded(
                                    flex: 1,
                                    child: _buildTimeWheel(
                                      value: modalHour,
                                      maxValue: 23,
                                      onChanged: (value) {
                                        setModalState(() => modalHour = value);
                                      },
                                      context: context,
                                    ),
                                  ),
                                ],
                                // Colon separator
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    ':',
                                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                                // Minute wheel
                                Expanded(
                                  flex: 1,
                                  child: _buildTimeWheel(
                                    value: modalMinute,
                                    maxValue: 59,
                                    onChanged: (value) {
                                      setModalState(() => modalMinute = value);
                                    },
                                    context: context,
                                  ),
                                ),
                                // AM/PM selector for 12-hour locales
                                if (is12HourLocale) ...[
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 72,
                                    child: _buildAmPmSelector(modalPeriod, (p) => setModalState(() => modalPeriod = p), context, l10n),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: defaultPadding * 1.5),
                    
                    // Quick presets
                    Text(
                      l10n.quickPresets,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: defaultPadding * 0.75),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildPresetChip('🌅', '09:00', 9, 0, setModalState, context),
                          const SizedBox(width: 8),
                          _buildPresetChip('☀️', '12:00', 12, 0, setModalState, context),
                          const SizedBox(width: 8),
                          _buildPresetChip('🌤️', '15:00', 15, 0, setModalState, context),
                          const SizedBox(width: 8),
                          _buildPresetChip('🌆', '18:00', 18, 0, setModalState, context),
                          const SizedBox(width: 8),
                          _buildPresetChip('🌙', '21:00', 21, 0, setModalState, context),
                        ],
                      ),
                    ),
                    const SizedBox(height: defaultPadding * 1.5),
                    
                    // Action buttons
                          Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            l10n.cancel,
                            false,
                            () => Navigator.pop(context),
                            context,
                          ),
                        ),
                        const SizedBox(width: defaultPadding),
                        Expanded(
                          child: _buildActionButton(
                            l10n.done,
                            true,
                            () {
                              // Convert modal values back to 24-hour hour
                              int finalHour = modalHour;
                              if (is12HourLocale) {
                                if (modalPeriod == 0) {
                                  finalHour = modalHour % 12; // 12 -> 0
                                } else {
                                  finalHour = modalHour % 12 + 12; // 12 -> 12
                                }
                              }
                              widget.onChanged(TimeOfDay(hour: finalHour, minute: modalMinute));
                              Navigator.pop(context);
                            },
                            context,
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
      },
    );
  }

  Widget _buildAmPmSelector(int selected, ValueChanged<int> onChanged, BuildContext context, AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => onChanged(0),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: selected == 0 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: greyColor.withValues(alpha: 0.2)),
            ),
            child: Text(
              'AM',
              style: TextStyle(
                color: selected == 0 ? Colors.white : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => onChanged(1),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: selected == 1 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: greyColor.withValues(alpha: 0.2)),
            ),
            child: Text(
              'PM',
              style: TextStyle(
                color: selected == 1 ? Colors.white : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeWheel({
    required int value,
    required int maxValue,
    required ValueChanged<int> onChanged,
    required BuildContext context,
  }) {
    final minValue = (maxValue == 12) ? 1 : 0;
    final itemCount = maxValue - minValue + 1;
    final initialIndex = (value - minValue).clamp(0, itemCount - 1);
    final controller = FixedExtentScrollController(initialItem: initialIndex);

    return Stack(
      alignment: Alignment.center,
      children: [
        // Selection highlight removed to keep the wheel visually compact and avoid a boxed look.
        // Wheel
        ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: 50,
          perspective: 0.003,
          diameterRatio: 1.2,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: (index) => onChanged(minValue + index),
          childDelegate: ListWheelChildLoopingListDelegate(
            children: List.generate(itemCount, (i) {
              final display = (minValue + i).toString().padLeft(2, '0');
              return Center(
                child: Text(
                  display,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildPresetChip(String emoji, String timeLabel, int hour, int minute, StateSetter setModalState, BuildContext context) {
    final isSelected = _selectedHour == hour && _selectedMinute == minute;
    
    return GestureDetector(
      onTap: () {
        setModalState(() {
          _selectedHour = hour;
          _selectedMinute = minute;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                  ],
                )
              : null,
          color: isSelected ? null : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : greyColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              timeLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, bool isPrimary, VoidCallback? onTap, BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 52,
        decoration: BoxDecoration(
          gradient: isPrimary && onTap != null
              ? LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.85),
                  ],
                )
              : null,
          color: isPrimary
              ? (onTap == null ? Theme.of(context).disabledColor : null)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: isPrimary
              ? null
              : Border.all(
                  color: greyColor.withValues(alpha: 0.3),
                  width: 1.5,
                ),
          boxShadow: isPrimary && onTap != null
              ? [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: isPrimary
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final l10n = AppLocalizations.of(context)!;
  final is12HourLocale = Localizations.localeOf(context).languageCode == 'en';
  final formattedTime = widget.value != null
    ? _formatDisplay(widget.value!, is12HourLocale)
    : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, size: 16, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              widget.label,
              style: AppTextStyles.fieldLabel(
                context,
                color: hasError ? Theme.of(context).colorScheme.error : null,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: defaultPadding * 0.5),
        GestureDetector(
          onTap: _showCustomTimePicker,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding,
              vertical: defaultPadding * 0.875,
            ),
            decoration: BoxDecoration(
              color: lightGreyColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: hasError
                    ? Theme.of(context).colorScheme.error.withValues(alpha: 0.5)
                    : greyColor.withValues(alpha: 0.5),
                width: hasError ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon moved to the label; remove leading icon from the field body to save space.
                Expanded(
                  child: Builder(builder: (ctx) {
                    // split formattedTime into time and period for compact inline rendering
                    String? timePart;
                    String? periodPart;
                    if (formattedTime != null && is12HourLocale) {
                      final parts = formattedTime.split(' ');
                      if (parts.length >= 2) {
                        timePart = parts[0];
                        periodPart = parts[1];
                      } else {
                        timePart = formattedTime;
                      }
                    } else {
                      timePart = formattedTime;
                    }

                    if (timePart != null) {
                      return Row(
                        children: [
                          Flexible(
                            child: Text(
                              timePart,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (periodPart != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              periodPart,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ],
                      );
                    }

                    return Text(
                      l10n.selectTime,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                    );
                  }),
                ),
                // Time description removed from inline field to keep the time display clean. It is available inside the picker modal.
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Button to check system 24-hour preference
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () {
              final uses24 = MediaQuery.of(context).alwaysUse24HourFormat;
              final msg = uses24 ? 'Device uses 24-hour format' : 'Device uses 12-hour format';
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: greyColor.withValues(alpha: 0.15)),
              ),
              child: Text(
                'Check 24-hour format',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        if (hasError) ...[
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
