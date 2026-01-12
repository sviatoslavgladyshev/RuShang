import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'text_styles.dart';

class CustomDatePicker extends StatefulWidget {
  final String label;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;
  final IconData icon;

  const CustomDatePicker({
    super.key,
    required this.label,
    required this.onChanged,
    this.value,
    required this.firstDate,
    required this.lastDate,
    this.errorText,
    this.icon = Icons.calendar_today,
  });

  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  late DateTime _displayMonth;

  @override
  void initState() {
    super.initState();
    _displayMonth = widget.value ?? DateTime.now();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _previousMonth() {
    setState(() {
      _displayMonth = DateTime(_displayMonth.year, _displayMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + 1);
    });
  }

  void _selectDate(DateTime date) {
    widget.onChanged(date);
    Navigator.pop(context);
  }

  void _showCustomDatePicker() {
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
          child: SingleChildScrollView(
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
                // Month/Year header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: _previousMonth,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      '${_getMonthName(_displayMonth.month)} ${_displayMonth.year}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                    ),
                    IconButton(
                      onPressed: _nextMonth,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding * 0.75),
                // Duration presets
                Wrap(
                  spacing: defaultPadding * 0.5,
                  runSpacing: defaultPadding * 0.5,
                  children: [
                    _buildDurationButtonModal('1 Week', DateTime.now().add(const Duration(days: 7)), setModalState, context),
                    _buildDurationButtonModal('2 Weeks', DateTime.now().add(const Duration(days: 14)), setModalState, context),
                    _buildDurationButtonModal('1 Month', DateTime.now().add(const Duration(days: 30)), setModalState, context),
                    _buildDurationButtonModal('2 Months', DateTime.now().add(const Duration(days: 60)), setModalState, context),
                    _buildDurationButtonModal('3 Months', DateTime.now().add(const Duration(days: 90)), setModalState, context),
                  ],
                ),
                const SizedBox(height: defaultPadding * 0.75),
                // Weekday headers
                Row(
                  children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                      .map((day) => Expanded(
                            child: Center(
                              child: Text(
                                day,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withOpacity(0.6),
                                    ),
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: defaultPadding * 0.5),
                // Calendar grid
                _buildCalendarGrid(context),
                const SizedBox(height: defaultPadding),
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
                        onPressed: widget.value != null
                            ? () => _selectDate(widget.value!)
                            : null,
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
      ),
    );
  }

  Widget _buildDurationButtonModal(String label, DateTime endDate, StateSetter setModalState, BuildContext context) {
    final isSelected = widget.value != null &&
        widget.value!.year == endDate.year &&
        widget.value!.month == endDate.month &&
        widget.value!.day == endDate.day;

    return GestureDetector(
      onTap: () {
        setModalState(() {
          widget.onChanged(endDate);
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
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
              ),
        ),
      ),
    );
  }

  Widget _buildCalendarGrid(BuildContext context) {
    final firstDayOfMonth = DateTime(_displayMonth.year, _displayMonth.month, 1);
    final lastDayOfMonth =
        DateTime(_displayMonth.year, _displayMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final firstWeekday = firstDayOfMonth.weekday % 7; // 0 = Sunday

    final List<Widget> calendarDays = [];

    // Empty cells for days before first day
    for (int i = 0; i < firstWeekday; i++) {
      calendarDays.add(const SizedBox.shrink());
    }

    // Days of the month
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_displayMonth.year, _displayMonth.month, day);
      final isSelected = widget.value != null &&
          widget.value!.year == date.year &&
          widget.value!.month == date.month &&
          widget.value!.day == date.day;
      final isToday = date.year == DateTime.now().year &&
          date.month == DateTime.now().month &&
          date.day == DateTime.now().day;
      final isInRange =
          date.isAfter(widget.firstDate) && date.isBefore(widget.lastDate) ||
              date.isAtSameMomentAs(widget.firstDate) ||
              date.isAtSameMomentAs(widget.lastDate);

      calendarDays.add(
        InkWell(
          onTap: isInRange ? () {
            setState(() {
              widget.onChanged(date);
            });
          } : null,
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : isToday
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
                      : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$day',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : isInRange
                              ? null
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.3),
                    ),
              ),
            ),
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.0,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: calendarDays,
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  Widget _buildDurationButton(String label, DateTime endDate) {
    final isSelected = widget.value != null &&
        widget.value!.year == endDate.year &&
        widget.value!.month == endDate.month &&
        widget.value!.day == endDate.day;

    return GestureDetector(
      onTap: () {
        setState(() {
          widget.onChanged(endDate);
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
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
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
    final formattedDate =
        widget.value != null ? _formatDate(widget.value!) : null;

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
          onTap: _showCustomDatePicker,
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
                    formattedDate ?? 'Select date',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: formattedDate != null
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
