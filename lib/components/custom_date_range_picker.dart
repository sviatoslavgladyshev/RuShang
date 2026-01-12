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
  int? _activeDurationDays;
  bool _selectingEndDate = false;

  @override
  void initState() {
    super.initState();
    _startDate = widget.startValue ?? DateTime.now();
    _endDate = widget.endValue ?? DateTime.now().add(const Duration(days: 7));
    _displayMonth = _startDate;
  }

  @override
  void didUpdateWidget(CustomDateRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startValue != oldWidget.startValue || widget.endValue != oldWidget.endValue) {
      _startDate = widget.startValue ?? DateTime.now();
      _endDate = widget.endValue ?? DateTime.now().add(const Duration(days: 7));
    }
  }

  String _formatDate(DateTime date, AppLocalizations l10n) {
    if (l10n.localeName == 'zh') {
      return '${date.month}月${date.day}日';
    } else if (l10n.localeName == 'ru') {
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}';
    }
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  String _formatFullDate(DateTime date, AppLocalizations l10n) {
    if (l10n.localeName == 'zh') {
      return '${date.year}年${date.month}月${date.day}日';
    } else if (l10n.localeName == 'ru') {
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    }
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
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

  int _daysBetween(DateTime from, DateTime to) {
    return to.difference(from).inDays;
  }

  void _showCustomDateRangePicker() {
    _selectingEndDate = false;
    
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
              child: SingleChildScrollView(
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
                            child: const Icon(Icons.date_range_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l10n.selectDateRange,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      
                      // Date range display cards
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateCard(
                              l10n.startDate,
                              _startDate,
                              !_selectingEndDate,
                              () => setModalState(() => _selectingEndDate = false),
                              context,
                              l10n,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${_daysBetween(_startDate, _endDate)} ${l10n.days}',
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: _buildDateCard(
                              l10n.endDate,
                              _endDate,
                              _selectingEndDate,
                              () => setModalState(() => _selectingEndDate = true),
                              context,
                              l10n,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      
                      // Quick duration presets
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildDurationChip('1 ${l10n.week}', 7, setModalState, context),
                            const SizedBox(width: 8),
                            _buildDurationChip('2 ${l10n.weeks}', 14, setModalState, context),
                            const SizedBox(width: 8),
                            _buildDurationChip('1 ${l10n.month}', 30, setModalState, context),
                            const SizedBox(width: 8),
                            _buildDurationChip('2 ${l10n.months}', 60, setModalState, context),
                            const SizedBox(width: 8),
                            _buildDurationChip('3 ${l10n.months}', 90, setModalState, context),
                          ],
                        ),
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      
                      // Month navigation
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: greyColor.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildNavButton(
                              Icons.chevron_left_rounded,
                              () => setModalState(() {
                                _displayMonth = DateTime(_displayMonth.year, _displayMonth.month - 1);
                              }),
                              context,
                            ),
                            Text(
                              '${_getMonthName(_displayMonth.month, l10n)} ${_displayMonth.year}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            _buildNavButton(
                              Icons.chevron_right_rounded,
                              () => setModalState(() {
                                _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + 1);
                              }),
                              context,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: defaultPadding),
                      
                      // Weekday headers
                      _buildWeekdayHeaders(l10n, context),
                      const SizedBox(height: 8),
                      
                      // Calendar grid
                      _buildCalendarGrid(context, setModalState, l10n),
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
                                widget.onChanged(DateRange(startDate: _startDate, endDate: _endDate));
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
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDateCard(String label, DateTime date, bool isActive, VoidCallback onTap, BuildContext context, AppLocalizations l10n) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(defaultPadding),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isActive ? null : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : greyColor.withValues(alpha: 0.3),
            width: isActive ? 2 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? Theme.of(context).colorScheme.primary
                        : greyColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatDate(date, l10n),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              '${date.year}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationChip(String label, int days, StateSetter setModalState, BuildContext context) {
    final isActive = _activeDurationDays == days;
    
    return GestureDetector(
      onTap: () {
        setModalState(() {
          _activeDurationDays = days;
          _startDate = DateTime.now();
          _endDate = DateTime.now().add(Duration(days: days));
          widget.onChanged(DateRange(startDate: _startDate, endDate: _endDate));
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                  ],
                )
              : null,
          color: isActive ? null : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : greyColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback onTap, BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: greyColor.withValues(alpha: 0.3),
          ),
        ),
        child: Icon(icon, color: Theme.of(context).colorScheme.onSurface, size: 24),
      ),
    );
  }

  Widget _buildWeekdayHeaders(AppLocalizations l10n, BuildContext context) {
    final weekdays = [
      l10n.sundayShort,
      l10n.mondayShort,
      l10n.tuesdayShort,
      l10n.wednesdayShort,
      l10n.thursdayShort,
      l10n.fridayShort,
      l10n.saturdayShort,
    ];
    
    return Row(
      children: weekdays.map((day) => Expanded(
        child: Center(
          child: Text(
            day,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              letterSpacing: 0.5,
            ),
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildCalendarGrid(BuildContext context, StateSetter setModalState, AppLocalizations l10n) {
    final firstDayOfMonth = DateTime(_displayMonth.year, _displayMonth.month, 1);
    final lastDayOfMonth = DateTime(_displayMonth.year, _displayMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final firstWeekday = firstDayOfMonth.weekday % 7;

    final List<Widget> calendarDays = [];

    for (int i = 0; i < firstWeekday; i++) {
      calendarDays.add(const SizedBox.shrink());
    }

    final today = DateTime.now();
    
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_displayMonth.year, _displayMonth.month, day);
      final isStart = date.year == _startDate.year &&
          date.month == _startDate.month &&
          date.day == _startDate.day;
      final isEnd = date.year == _endDate.year &&
          date.month == _endDate.month &&
          date.day == _endDate.day;
      final isInRange = date.isAfter(_startDate) && date.isBefore(_endDate);
      final isToday = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      final isInValidRange = (date.isAfter(widget.firstDate) || date.isAtSameMomentAs(widget.firstDate)) &&
          (date.isBefore(widget.lastDate) || date.isAtSameMomentAs(widget.lastDate));

      calendarDays.add(
        GestureDetector(
          onTap: isInValidRange
              ? () {
                  setModalState(() {
                    _activeDurationDays = null;
                    if (_selectingEndDate) {
                      if (date.isBefore(_startDate)) {
                        _endDate = _startDate;
                        _startDate = date;
                      } else {
                        _endDate = date;
                      }
                      _selectingEndDate = false;
                    } else {
                      if (date.isAfter(_endDate)) {
                        _startDate = _endDate;
                        _endDate = date;
                      } else {
                        _startDate = date;
                      }
                      _selectingEndDate = true;
                    }
                    widget.onChanged(DateRange(startDate: _startDate, endDate: _endDate));
                  });
                }
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              gradient: isStart || isEnd
                  ? LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                      ],
                    )
                  : null,
              color: isStart || isEnd
                  ? null
                  : isInRange
                      ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
                      : Colors.transparent,
              shape: BoxShape.circle,
              boxShadow: isStart || isEnd
                  ? [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
              border: isToday && !isStart && !isEnd
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    )
                  : null,
            ),
            child: Center(
              child: Text(
                '$day',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: isStart || isEnd || isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isStart || isEnd
                      ? Colors.white
                      : isInValidRange
                          ? (isToday ? Theme.of(context).colorScheme.primary : null)
                          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.25),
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
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      children: calendarDays,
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
          onTap: _showCustomDateRangePicker,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_formatFullDate(_startDate, l10n)} - ${_formatFullDate(_endDate, l10n)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_daysBetween(_startDate, _endDate)} ${l10n.days}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  size: 22,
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
