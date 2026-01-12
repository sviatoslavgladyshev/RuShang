import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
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

  void _selectTime() {
    final selectedTime = TimeOfDay(hour: _selectedHour, minute: _selectedMinute);
    widget.onChanged(selectedTime);
    Navigator.pop(context);
  }

  void _showCustomTimePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: defaultPadding,
              right: defaultPadding,
              top: defaultPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(bottom: defaultPadding),
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
                // Title
                Text(
                  'Select Time',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                ),
                const SizedBox(height: defaultPadding * 1.5),
                // Time picker display - Friendly UI
                Container(
                  padding: const EdgeInsets.all(defaultPadding * 1.5),
                  decoration: BoxDecoration(
                    color: lightGreyColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: greyColor.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Large time display
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Hour
                          _buildTimeColumnModal(
                            value: _selectedHour,
                            maxValue: 23,
                            onChanged: (value) {
                              setModalState(() => _selectedHour = value);
                            },
                            context: context,
                          ),
                          Text(
                            ':',
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          // Minute
                          _buildTimeColumnModal(
                            value: _selectedMinute,
                            maxValue: 59,
                            onChanged: (value) {
                              setModalState(() => _selectedMinute = value);
                            },
                            context: context,
                          ),
                        ],
                      ),
                      const SizedBox(height: defaultPadding),
                      Text(
                        'Tap arrows to adjust',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: defaultPadding * 1.5),
                // Common time presets
                Wrap(
                  spacing: defaultPadding * 0.5,
                  runSpacing: defaultPadding * 0.5,
                  children: [
                    _buildPresetButtonModal(9, 0, 'Morning', setModalState, context),
                    _buildPresetButtonModal(12, 0, 'Noon', setModalState, context),
                    _buildPresetButtonModal(15, 0, 'Afternoon', setModalState, context),
                    _buildPresetButtonModal(18, 0, 'Evening', setModalState, context),
                  ],
                ),
                const SizedBox(height: defaultPadding * 1.5),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _selectTime,
                        child: Text('OK',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                )),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding * 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeColumnModal({
    required int value,
    required int maxValue,
    required ValueChanged<int> onChanged,
    required BuildContext context,
  }) {
    return SizedBox(
      width: 80,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              int newValue = value + 1;
              if (newValue > maxValue) newValue = 0;
              onChanged(newValue);
            },
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: lightGreyColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(
                  Icons.expand_less,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding * 0.25),
          Text(
            value.toString().padLeft(2, '0'),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: defaultPadding * 0.25),
          GestureDetector(
            onTap: () {
              int newValue = value - 1;
              if (newValue < 0) newValue = maxValue;
              onChanged(newValue);
            },
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: lightGreyColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(
                  Icons.expand_more,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetButtonModal(int hour, int minute, String label, StateSetter setModalState, BuildContext context) {
    final isSelected = _selectedHour == hour && _selectedMinute == minute;
    return GestureDetector(
      onTap: () {
        setModalState(() {
          _selectedHour = hour;
          _selectedMinute = minute;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding, vertical: defaultPadding * 0.5),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary : lightGreyColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : greyColor.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
              ),
        ),
      ),
    );
  }

  Widget _buildTimeColumn({
    required int value,
    required int maxValue,
    required ValueChanged<int> onChanged,
  }) {
    return SizedBox(
      width: 80,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              int newValue = value + 1;
              if (newValue > maxValue) newValue = 0;
              onChanged(newValue);
            },
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: lightGreyColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(
                  Icons.expand_less,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding * 0.25),
          Text(
            value.toString().padLeft(2, '0'),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: defaultPadding * 0.25),
          GestureDetector(
            onTap: () {
              int newValue = value - 1;
              if (newValue < 0) newValue = maxValue;
              onChanged(newValue);
            },
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: lightGreyColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(
                  Icons.expand_more,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetButton(int hour, int minute, String label) {
    final isSelected = _selectedHour == hour && _selectedMinute == minute;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedHour = hour;
          _selectedMinute = minute;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding, vertical: defaultPadding * 0.5),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary : lightGreyColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : greyColor.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final formattedTime =
        widget.value != null ? _formatTime(widget.value!.hour, widget.value!.minute) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.fieldLabel(
            context,
            color: hasError ? Theme.of(context).colorScheme.error : null,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: defaultPadding * 0.5),
        InkWell(
          onTap: _showCustomTimePicker,
          borderRadius: BorderRadius.circular(20),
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
                    ? Theme.of(context).colorScheme.error.withOpacity(0.5)
                    : greyColor.withOpacity(0.5),
                width: hasError ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  widget.icon,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  size: 20,
                ),
                const SizedBox(width: defaultPadding * 0.75),
                Expanded(
                  child: Text(
                    formattedTime ?? 'Select time',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: formattedTime != null
                              ? null
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.4),
                        ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.5),
                  size: 20,
                ),
              ],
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
