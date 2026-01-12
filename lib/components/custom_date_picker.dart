import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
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
  DateTime? _tempSelectedDate;

  @override
  void initState() {
    super.initState();
    _displayMonth = widget.value ?? DateTime.now();
    _tempSelectedDate = widget.value;
  }

  String _formatDate(DateTime date, [AppLocalizations? l10n]) {
    if (l10n != null && l10n.localeName == 'zh') {
      return '${date.year}年${date.month}月${date.day}日';
    } else if (l10n != null && l10n.localeName == 'ru') {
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

  void _showCustomDatePicker() {
    _tempSelectedDate = widget.value;
    _displayMonth = widget.value ?? DateTime.now();
    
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
                            child: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l10n.selectDate,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      
                      // Selected date display
                      if (_tempSelectedDate != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: defaultPadding, horizontal: defaultPadding * 1.25),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _formatDate(_tempSelectedDate!, l10n),
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getWeekdayName(_tempSelectedDate!.weekday, l10n),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: defaultPadding * 1.5),
                      
                      // Quick presets
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildPresetChip(l10n.today, DateTime.now(), setModalState, context, l10n),
                            const SizedBox(width: 8),
                            _buildPresetChip(l10n.tomorrow, DateTime.now().add(const Duration(days: 1)), setModalState, context, l10n),
                            const SizedBox(width: 8),
                            _buildPresetChip('1 ${l10n.week}', DateTime.now().add(const Duration(days: 7)), setModalState, context, l10n),
                            const SizedBox(width: 8),
                            _buildPresetChip('2 ${l10n.weeks}', DateTime.now().add(const Duration(days: 14)), setModalState, context, l10n),
                            const SizedBox(width: 8),
                            _buildPresetChip('1 ${l10n.month}', DateTime.now().add(const Duration(days: 30)), setModalState, context, l10n),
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
                            GestureDetector(
                              onTap: () => _showYearMonthPicker(context, setModalState, l10n),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${_getMonthName(_displayMonth.month, l10n)} ${_displayMonth.year}',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 20,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ],
                                ),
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
                              _tempSelectedDate != null
                                  ? () {
                                      widget.onChanged(_tempSelectedDate!);
                                      Navigator.pop(context);
                                    }
                                  : null,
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

  Widget _buildPresetChip(String label, DateTime date, StateSetter setModalState, BuildContext context, AppLocalizations l10n) {
    final isSelected = _tempSelectedDate != null &&
        _tempSelectedDate!.year == date.year &&
        _tempSelectedDate!.month == date.month &&
        _tempSelectedDate!.day == date.day;
    
    return GestureDetector(
      onTap: () {
        setModalState(() {
          _tempSelectedDate = date;
          _displayMonth = date;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
          borderRadius: BorderRadius.circular(20),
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
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
          ),
        ),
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
      final isSelected = _tempSelectedDate != null &&
          _tempSelectedDate!.year == date.year &&
          _tempSelectedDate!.month == date.month &&
          _tempSelectedDate!.day == date.day;
      final isToday = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      final isInRange = (date.isAfter(widget.firstDate) || date.isAtSameMomentAs(widget.firstDate)) &&
          (date.isBefore(widget.lastDate) || date.isAtSameMomentAs(widget.lastDate));

      calendarDays.add(
        GestureDetector(
          onTap: isInRange
              ? () {
                  setModalState(() {
                    _tempSelectedDate = date;
                  });
                }
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected
                  ? null
                  : isToday
                      ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
                      : Colors.transparent,
              shape: BoxShape.circle,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
              border: isToday && !isSelected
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
                  fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : isInRange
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

  void _showYearMonthPicker(BuildContext context, StateSetter setModalState, AppLocalizations l10n) {
    int selectedYear = _displayMonth.year;
    int selectedMonth = _displayMonth.month;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setYearMonthState) => Container(
          height: 350,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Text(
                  l10n.selectMonthYear,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    // Year picker
                    Expanded(
                      child: _buildWheelPicker(
                        items: List.generate(20, (i) => (DateTime.now().year - 5 + i).toString()),
                        selectedIndex: selectedYear - (DateTime.now().year - 5),
                        onChanged: (index) {
                          setYearMonthState(() {
                            selectedYear = DateTime.now().year - 5 + index;
                          });
                        },
                        context: context,
                      ),
                    ),
                    // Month picker
                    Expanded(
                      child: _buildWheelPicker(
                        items: List.generate(12, (i) => _getMonthName(i + 1, l10n)),
                        selectedIndex: selectedMonth - 1,
                        onChanged: (index) {
                          setYearMonthState(() {
                            selectedMonth = index + 1;
                          });
                        },
                        context: context,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: _buildActionButton(
                  l10n.done,
                  true,
                  () {
                    setModalState(() {
                      _displayMonth = DateTime(selectedYear, selectedMonth);
                    });
                    Navigator.pop(ctx);
                  },
                  context,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWheelPicker({
    required List<String> items,
    required int selectedIndex,
    required ValueChanged<int> onChanged,
    required BuildContext context,
  }) {
    final controller = FixedExtentScrollController(initialItem: selectedIndex);
    
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 44,
      perspective: 0.005,
      diameterRatio: 1.5,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: items.length,
        builder: (context, index) {
          final isSelected = index == selectedIndex;
          return Center(
            child: Text(
              items[index],
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                fontSize: isSelected ? 18 : 16,
              ),
            ),
          );
        },
      ),
    );
  }

  String _getWeekdayName(int weekday, AppLocalizations l10n) {
    switch (weekday) {
      case 1: return l10n.monday;
      case 2: return l10n.tuesday;
      case 3: return l10n.wednesday;
      case 4: return l10n.thursday;
      case 5: return l10n.friday;
      case 6: return l10n.saturday;
      case 7: return l10n.sunday;
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final l10n = AppLocalizations.of(context)!;
    final formattedDate = widget.value != null ? _formatDate(widget.value!, l10n) : null;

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
            if (formattedDate != null) ...[
              const SizedBox(width: 10),
              Text(
                formattedDate,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: defaultPadding * 0.5),
        GestureDetector(
          onTap: _showCustomDatePicker,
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
                  child: Text(
                    l10n.selectDate,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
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
