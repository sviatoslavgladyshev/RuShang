import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';

class MetricCalendar extends StatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;

  const MetricCalendar({
    super.key,
    this.startDate,
    this.endDate,
  });

  @override
  State<MetricCalendar> createState() => _MetricCalendarState();
}

class _MetricCalendarState extends State<MetricCalendar> {
  final DateTime _today = DateTime.now();
  late DateTime _currentMonth;
  
  DateTime? _start;
  DateTime? _end;

  @override
  void initState() {
    super.initState();
    _start = widget.startDate;
    _end = widget.endDate;
    final initial = _start ?? _today;
    _currentMonth = DateTime(initial.year, initial.month, 1);
  }

  // --- Logic ---

  int _daysInMonth(DateTime date) => DateTime(date.year, date.month + 1, 0).day;
  
  int _firstDayOffset(DateTime date) {
    return DateTime(date.year, date.month, 1).weekday;
  }

  bool _isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isInRange(DateTime date) {
    if (_start == null || _end == null) return false;
    final d = DateTime(date.year, date.month, date.day);
    final s = DateTime(_start!.year, _start!.month, _start!.day);
    final e = DateTime(_end!.year, _end!.month, _end!.day);
    return d.isAfter(s) && d.isBefore(e);
  }

  void _onDateTapped(int day) {
    final tapped = DateTime(_currentMonth.year, _currentMonth.month, day);
    
    setState(() {
      if (_start != null && _end == null && tapped.isAfter(_start!)) {
        _end = tapped;
      } else {
        _start = tapped;
        _end = null;
      }
    });
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  List<String> _shortMonthNames(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return List.generate(
      12,
      (i) => intl.DateFormat.MMM(locale).format(DateTime(2000, i + 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Shadcn Colors
    final borderColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final textColor = isDark ? Colors.white : Colors.black;
    final mutedBg = isDark ? Colors.grey[800]! : Colors.grey[100]!;

    return Container(
      width: 320,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- HEADER ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ShadcnIconButton(
                icon: Icons.chevron_left,
                onTap: () => setState(() {
                  _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
                }),
              ),
              // Month & Year Pickers
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ShadcnPickerButton(
                    label: _capitalize(_shortMonthNames(context)[_currentMonth.month - 1]),
                    onTap: () async {
                      final picked = await _showMonthPicker(context, _currentMonth);
                      if (picked != null) {
                        setState(() => _currentMonth = DateTime(_currentMonth.year, picked, 1));
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  _ShadcnPickerButton(
                    label: '${_currentMonth.year}',
                    isBold: true,
                    onTap: () async {
                      final picked = await _showYearPicker(context, _currentMonth.year);
                      if (picked != null) {
                        setState(() => _currentMonth = DateTime(picked, _currentMonth.month, 1));
                      }
                    },
                  ),
                ],
              ),
              _ShadcnIconButton(
                icon: Icons.chevron_right,
                onTap: () => setState(() {
                  _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
                }),
              ),
            ],
          ),
          
          const SizedBox(height: 12), // Reduced gap

          // --- WEEKDAY LABELS ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'].map((d) => 
              SizedBox(
                width: 32,
                child: Center(
                  child: Text(d, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                ),
              )
            ).toList(),
          ),
          
          const SizedBox(height: 8), // Minimal gap before grid

          // --- DAYS GRID ---
          SizedBox(
            height: 240,
            child: GridView.builder(
              padding: EdgeInsets.zero, // Remove internal padding causing "gay"/gap
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 2,
                crossAxisSpacing: 0,
                childAspectRatio: 1,
              ),
              itemCount: 42,
              itemBuilder: (context, index) {
                final int firstDay = _firstDayOffset(_currentMonth);
                final int day = index - (firstDay - 2); 
                
                if (day < 1 || day > _daysInMonth(_currentMonth)) {
                  return const SizedBox();
                }

                final date = DateTime(_currentMonth.year, _currentMonth.month, day);
                final isSelectedStart = _isSameDay(date, _start);
                final isSelectedEnd = _isSameDay(date, _end);
                final inRange = _isInRange(date);
                final isToday = _isSameDay(date, _today);

                BoxDecoration? decoration;
                Color txtColor = textColor;
                FontWeight weight = FontWeight.normal;

                if (isSelectedStart || isSelectedEnd) {
                  decoration = BoxDecoration(
                    color: isDark ? Colors.white : Colors.black,
                    borderRadius: BorderRadius.horizontal(
                      left: isSelectedStart && _end != null ? const Radius.circular(4) : const Radius.circular(4),
                      right: isSelectedEnd && _start != null ? const Radius.circular(4) : const Radius.circular(4),
                    ),
                  );
                  if (_end == null || isSelectedStart == isSelectedEnd) {
                     decoration = BoxDecoration(
                      color: isDark ? Colors.white : Colors.black,
                      borderRadius: BorderRadius.circular(4),
                    );
                  }
                  txtColor = isDark ? Colors.black : Colors.white;
                  weight = FontWeight.bold;
                } else if (inRange) {
                  decoration = BoxDecoration(
                    color: mutedBg,
                    shape: BoxShape.rectangle,
                  );
                } else if (isToday) {
                  decoration = BoxDecoration(
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(4),
                  );
                }

                return GestureDetector(
                  onTap: () => _onDateTapped(day),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    decoration: decoration,
                    child: Center(
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: txtColor,
                          fontWeight: weight,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 16),
          
          // --- FOOTER (Left/Right Buttons) ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, // Split buttons
            children: [
              // Cancel
              SizedBox(
                height: 32, // Smaller height
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: BorderSide(color: borderColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    minimumSize: const Size(64, 32),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                ),
              ),
              
              // OK
              SizedBox(
                height: 32, // Smaller height
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : Colors.black,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    minimumSize: const Size(64, 32),
                  ),
                  onPressed: () {
                    if (_start != null) {
                      Navigator.of(context).pop([_start!, _end ?? _start!]);
                    } else {
                       Navigator.of(context).pop();
                    }
                  },
                  child: Text(l10n.ok, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- PICKERS (Updated Text Color) ---

  Future<int?> _showMonthPicker(BuildContext ctx, DateTime current) {
    final l10n = AppLocalizations.of(ctx)!;
    
    return showDialog<int>(
      context: ctx,
      builder: (c) => Dialog(
        backgroundColor: Theme.of(ctx).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 280,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.selectMonth, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2.0,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, i) {
                  final m = i + 1;
                  return _ShadcnOption(
                    label: _capitalize(_shortMonthNames(ctx)[i]),
                    isSelected: m == current.month,
                    onTap: () => Navigator.of(c).pop(m),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<int?> _showYearPicker(BuildContext ctx, int currentYear) {
    final l10n = AppLocalizations.of(ctx)!;
    final start = _today.year - 6; 
    
    return showDialog<int>(
      context: ctx,
      builder: (c) => Dialog(
        backgroundColor: Theme.of(ctx).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 280,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.selectYear, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2.0,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, i) {
                  final year = start + i;
                  return _ShadcnOption(
                    label: '$year',
                    isSelected: year == currentYear,
                    onTap: () => Navigator.of(c).pop(year),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Styles ---

class _ShadcnPickerButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isBold;

  const _ShadcnPickerButton({required this.label, required this.onTap, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
            color: isDark ? Colors.transparent : Colors.white,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              fontSize: 14,
              // Forced black in light mode as requested
              color: isDark ? Colors.white : Colors.black, 
            ),
          ),
        ),
      ),
    );
  }
}

class _ShadcnIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ShadcnIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
          ),
          child: Icon(icon, size: 16, color: isDark ? Colors.white : Colors.black),
        ),
      ),
    );
  }
}

class _ShadcnOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ShadcnOption({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? (isDark ? Colors.white : Colors.black) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected 
                  ? (isDark ? Colors.white : Colors.black) 
                  : (isDark ? Colors.grey[800]! : Colors.grey[300]!)
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? (isDark ? Colors.black : Colors.white) : (isDark ? Colors.white : Colors.black87),
              ),
            ),
          ),
        ),
      ),
    );
  }
}