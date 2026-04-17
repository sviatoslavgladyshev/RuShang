import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Vendored replacement of `flutter_customizable_calendar` with a lightweight,
/// self-contained month grid. This implementation avoids the built-in
/// Material header so the app can supply a custom shadcn-style header.
class CustomizableCalendar extends StatefulWidget {
  final DateTime? initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime>? onDateChanged;
  final Color? highlightColor;
  final Locale? locale;

  const CustomizableCalendar({
    super.key,
    this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.onDateChanged,
    this.highlightColor,
    this.locale,
  });

  @override
  State<CustomizableCalendar> createState() => _CustomizableCalendarState();
}

class _CustomizableCalendarState extends State<CustomizableCalendar> {
  late DateTime _visibleMonth; // first day of visible month
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final init = widget.initialDate ?? DateTime.now();
    _visibleMonth = DateTime(init.year, init.month, 1);
    _selected = null;
  }

  @override
  void didUpdateWidget(covariant CustomizableCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the parent changed the initialDate/selected, update the visible
    // month so the grid follows the external selection (e.g. header arrows).
    if (oldWidget.initialDate != widget.initialDate) {
      final init = widget.initialDate ?? DateTime.now();
      setState(() {
        _visibleMonth = DateTime(init.year, init.month, 1);
      });
    }
  }

  void _onDayTap(DateTime day) {
    if (day.isBefore(_stripTime(widget.firstDate)) ||
        day.isAfter(_stripTime(widget.lastDate))) return;
    setState(() => _selected = day);
    widget.onDateChanged?.call(day);
  }

  DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.highlightColor ?? theme.colorScheme.primary;
    // Use a slightly larger, clearer text style for date numbers
    final textStyle = theme.textTheme.bodyMedium?.copyWith(fontSize: 14);
    final localeName = widget.locale?.toLanguageTag() ??
        Localizations.localeOf(context).toLanguageTag();

    final weekdayLabels = _weekdayLabels(localeName);

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth.isFinite && constraints.maxWidth > 0
          ? constraints.maxWidth
          : MediaQuery.of(context).size.width;
      final cellSize = width / 7.0;
      final gridHeight = cellSize * 6.0; // 6 weeks

      // reserve some height for weekday labels + padding
      const labelReserved = 40.0;
      final maxH = constraints.maxHeight.isFinite && constraints.maxHeight > 0
          ? constraints.maxHeight
          : double.infinity;
      final availableForGrid =
          maxH.isFinite ? (maxH - labelReserved) : gridHeight;
      final usedGridHeight = availableForGrid.isFinite
          ? availableForGrid.clamp(0.0, gridHeight)
          : gridHeight;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // weekday labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
            child: Row(
              children: weekdayLabels
                  .map((w) =>
                      Expanded(child: Center(child: Text(w, style: textStyle))))
                  .toList(),
            ),
          ),
          SizedBox(
            height: usedGridHeight,
            child: _buildMonthGrid(color, textStyle, cellSize),
          ),
        ],
      );
    });
  }

  List<String> _weekdayLabels(String locale) {
    final labels = <String>[];
    // Use Monday..Sunday to match many locales' convention; adapt if needed.
    for (var i = DateTime.monday; i <= DateTime.sunday; i++) {
      // Create a date for each weekday (choose a week that includes the weekday)
      final base = DateTime(2020, 8, 3 + (i - DateTime.monday));
      labels.add(DateFormat.E(locale).format(base));
    }
    return labels;
  }

  Widget _buildMonthGrid(
      Color highlightColor, TextStyle? textStyle, double cellSize) {
    final firstOfMonth = _visibleMonth;

    // Determine the weekday index (1..7) of the 1st of month. We'll display
    // a 6x7 grid starting from the Monday of the first week containing day 1.
    final firstWeekday =
        DateTime(firstOfMonth.year, firstOfMonth.month, 1).weekday;
    // offset from Monday (1) -> 0-based
    final leading = (firstWeekday - DateTime.monday) % 7;

    final totalCells = 42; // 6 weeks
    final cells = List<DateTime>.generate(totalCells, (i) {
      final dayIndex = i - leading + 1;
      return DateTime(firstOfMonth.year, firstOfMonth.month, dayIndex);
    });

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.0,
      ),
      itemCount: cells.length,
      itemBuilder: (context, index) {
        final day = cells[index];
        final inMonth = day.month == _visibleMonth.month;
        final disabled = day.isBefore(_stripTime(widget.firstDate)) ||
            day.isAfter(_stripTime(widget.lastDate));

        // Do not render days that belong to previous/next month — leave the
        // grid cell empty so only current-month dates are shown.
        if (!inMonth) {
          return Container();
        }
        final selected = _selected != null && _isSameDay(day, _selected!);
        // only mark "today" when the day belongs to the currently visible month
        final isToday = inMonth && _isSameDay(day, DateTime.now());

        final textColor =
            disabled ? Theme.of(context).disabledColor : Colors.black;

        return GestureDetector(
          onTap: disabled || !inMonth ? null : () => _onDayTap(day),
          behavior: HitTestBehavior.opaque,
          child: Container(
            alignment: Alignment.center,
            child: isToday
                ? SizedBox(
                    width: cellSize,
                    height: cellSize,
                    child: Center(
                      child: Container(
                        width: cellSize * 0.62,
                        height: cellSize * 0.62,
                        decoration: const BoxDecoration(
                            color: Colors.black, shape: BoxShape.circle),
                        child: Center(
                          child: Text(
                            '${day.day}',
                            style: textStyle?.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  )
                : selected
                    ? AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: cellSize,
                        height: cellSize,
                        decoration: BoxDecoration(
                            color: highlightColor, shape: BoxShape.circle),
                        padding: const EdgeInsets.all(6),
                        child: Center(
                          child: Text(
                            '${day.day}',
                            style: textStyle?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary),
                          ),
                        ),
                      )
                    : AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: cellSize,
                        height: cellSize,
                        padding: const EdgeInsets.all(6),
                        child: Center(
                          child: Text(
                            '${day.day}',
                            style: textStyle?.copyWith(color: textColor),
                          ),
                        ),
                      ),
          ),
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
