import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'text_styles.dart';

class CustomDateRangePicker extends StatefulWidget {
  final String label;
  final DateTime? startValue;
  final DateTime? endValue;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateRange> onChanged;
  final String? errorText;
  final IconData icon;

  const CustomDateRangePicker({
    super.key,
    required this.label,
    required this.onChanged,
    this.startValue,
    this.endValue,
    required this.firstDate,
    required this.lastDate,
    this.errorText,
    this.icon = Icons.calendar_today,
  });

  @override
  State<CustomDateRangePicker> createState() => _CustomDateRangePickerState();
}

class DateRange {
  final DateTime startDate;
  final DateTime endDate;

  DateRange({required this.startDate, required this.endDate});
}

class _CustomDateRangePickerState extends State<CustomDateRangePicker> {
  late DateTime _displayMonth;
  late DateTime _startDate;
  late DateTime _endDate;
  int? _activeDurationDays; // Tracks which preset is active (7, 14, 30, 60, 90)
  bool _endDateManuallySet = false;

  @override
  void initState() {
    super.initState();
    _startDate = widget.startValue ?? DateTime.now();
    _endDate = widget.endValue ?? DateTime.now();
    _displayMonth = _startDate;
  }

  @override
  void didUpdateWidget(CustomDateRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startValue != oldWidget.startValue || widget.endValue != oldWidget.endValue) {
      _startDate = widget.startValue ?? DateTime.now();
      _endDate = widget.endValue ?? DateTime.now();
    }
  }

  String _formatDate(DateTime date, [AppLocalizations? l10n]) {
    if (l10n != null && l10n.localeName == 'zh') {
      // Chinese format: 2025年1月12日
      return '${date.year}年${date.month}月${date.day}日';
    } else if (l10n != null && l10n.localeName == 'ru') {
      // Russian format: 12.01.2025
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    }
    // English format: 2025-01-12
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

  void _selectDateInRange(DateTime date, StateSetter setModalState) {
    setModalState(() {
      if (date.isBefore(_startDate) || date.isAtSameMomentAs(_startDate)) {
        // Set as start date
        _startDate = date;
        // If a preset is active and endDate was auto-calculated, recalculate it
        if (_activeDurationDays != null && !_endDateManuallySet) {
          _endDate = date.add(Duration(days: _activeDurationDays!));
        }
      } else {
        // Set as end date
        _endDate = date;
        _endDateManuallySet = true;
      }
      widget.onChanged(DateRange(startDate: _startDate, endDate: _endDate));
    });
  }

  void _applyDurationPreset(int days, StateSetter setModalState) {
    setModalState(() {
      _startDate = DateTime.now();
      _endDate = _startDate.add(Duration(days: days));
      _activeDurationDays = days;
      _endDateManuallySet = false;
      widget.onChanged(DateRange(startDate: _startDate, endDate: _endDate));
    });
  }

  void _showCustomDateRangePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return StatefulBuilder(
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
                  // Title
                  Text(
                    l10n.selectDateRange,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                  ),
                  const SizedBox(height: defaultPadding),
                  // Start and End date display
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(defaultPadding),
                          decoration: BoxDecoration(
                            color: lightGreyColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: greyColor.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.startDate,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: defaultPadding * 0.25),
                              Text(
                                _formatDate(_startDate, l10n),
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: defaultPadding),
                      Icon(
                        Icons.arrow_forward,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(defaultPadding),
                          decoration: BoxDecoration(
                            color: lightGreyColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: greyColor.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.endDate,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: defaultPadding * 0.25),
                              Text(
                                _formatDate(_endDate, l10n),
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  // Duration presets
                  Text(
                    l10n.quickPresets,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: defaultPadding * 0.75),
                  Wrap(
                    spacing: defaultPadding * 0.5,
                    runSpacing: defaultPadding * 0.5,
                    children: [
                      _buildPresetButtonRange(7, '1 Week', setModalState, context),
                      _buildPresetButtonRange(14, '2 Weeks', setModalState, context),
                      _buildPresetButtonRange(30, '1 Month', setModalState, context),
                      _buildPresetButtonRange(60, '2 Months', setModalState, context),
                      _buildPresetButtonRange(90, '3 Months', setModalState, context),
                    ],
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  // Month/Year header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: _previousMonth,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(
                        '${_getMonthName(_displayMonth.month, l10n)} ${_displayMonth.year}',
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
                  const SizedBox(height: defaultPadding * 0.5),
                  // Weekday headers
                  Row(
                    children: [
                      _buildWeekdayHeader('sundayShort', l10n, context),
                      _buildWeekdayHeader('mondayShort', l10n, context),
                      _buildWeekdayHeader('tuesdayShort', l10n, context),
                      _buildWeekdayHeader('wednesdayShort', l10n, context),
                      _buildWeekdayHeader('thursdayShort', l10n, context),
                      _buildWeekdayHeader('fridayShort', l10n, context),
                      _buildWeekdayHeader('saturdayShort', l10n, context),
                    ],
                  ),
                  const SizedBox(height: defaultPadding * 0.5),
                  // Calendar grid
                  _buildCalendarGrid(context, setModalState),
                  const SizedBox(height: defaultPadding * 1.5),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(l10n.cancel,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(l10n.done,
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
      },
    );
  }

  Widget _buildCalendarGrid(BuildContext context, StateSetter setModalState) {
    final firstDayOfMonth = DateTime(_displayMonth.year, _displayMonth.month, 1);
    final lastDayOfMonth = DateTime(_displayMonth.year, _displayMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final firstWeekday = firstDayOfMonth.weekday % 7;

    final List<Widget> calendarDays = [];

    for (int i = 0; i < firstWeekday; i++) {
      calendarDays.add(const SizedBox.shrink());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_displayMonth.year, _displayMonth.month, day);
      final isStart = date.year == _startDate.year &&
          date.month == _startDate.month &&
          date.day == _startDate.day;
      final isEnd = date.year == _endDate.year &&
          date.month == _endDate.month &&
          date.day == _endDate.day;
      final isInRange = date.isAfter(_startDate) && date.isBefore(_endDate);
      final isInRangeBoundary = isStart || isEnd || isInRange;
      final isInFutureRange = date.isAfter(widget.firstDate) && date.isBefore(widget.lastDate) ||
          date.isAtSameMomentAs(widget.firstDate) ||
          date.isAtSameMomentAs(widget.lastDate);

      calendarDays.add(
        InkWell(
          onTap: isInFutureRange ? () => _selectDateInRange(date, setModalState) : null,
          child: Container(
            decoration: BoxDecoration(
              color: isStart || isEnd
                  ? Theme.of(context).colorScheme.primary
                  : isInRange
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                      : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$day',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: isStart || isEnd ? FontWeight.w700 : FontWeight.w500,
                      color: isStart || isEnd
                          ? Colors.white
                          : isInRangeBoundary
                              ? null
                              : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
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

  Widget _buildPresetButtonRange(int days, String label, StateSetter setModalState, BuildContext context) {
    final isActive = _activeDurationDays == days;
    return GestureDetector(
      onTap: () => _applyDurationPreset(days, setModalState),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding, vertical: defaultPadding * 0.5),
        decoration: BoxDecoration(
          color: isActive ? Theme.of(context).colorScheme.primary : lightGreyColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : greyColor.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : Theme.of(context).colorScheme.onSurface,
              ),
        ),
      ),
    );
  }

  String _getMonthName(int month, AppLocalizations l10n) {
    switch (month) {
      case 1: return l10n.january;
      case 2: return l10n.february;
      case 3: return l10n.march;
      case 4: return l10n.april;
      case 5: return l10n.may;
      case 6: return l10n.june;
      case 7: return l10n.july;
      case 8: return l10n.august;
      case 9: return l10n.september;
      case 10: return l10n.october;
      case 11: return l10n.november;
      case 12: return l10n.december;
      default: return '';
    }
  }

  Widget _buildWeekdayHeader(String key, AppLocalizations l10n, BuildContext context) {
    String getText() {
      switch (key) {
        case 'sundayShort': return l10n.sundayShort;
        case 'mondayShort': return l10n.mondayShort;
        case 'tuesdayShort': return l10n.tuesdayShort;
        case 'wednesdayShort': return l10n.wednesdayShort;
        case 'thursdayShort': return l10n.thursdayShort;
        case 'fridayShort': return l10n.fridayShort;
        case 'saturdayShort': return l10n.saturdayShort;
        default: return '';
      }
    }

    return Expanded(
      child: Center(
        child: Text(
          getText(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final l10n = AppLocalizations.of(context)!;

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
          onTap: _showCustomDateRangePicker,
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
                    '${_formatDate(_startDate, l10n)} - ${_formatDate(_endDate, l10n)}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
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
