import 'dart:math' as math;
import 'package:intl/intl.dart' as intl;
import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:flutter_customizable_calendar/flutter_customizable_calendar.dart';

// NOTE: using a fixed readable horizontal spacing for points so the chart
// can be rendered wider than the viewport and scrolled horizontally.

class MetricDetailScreen extends StatefulWidget {
  final String title;
  final String value;
  final Color color;

  const MetricDetailScreen({super.key, required this.title, required this.value, required this.color});

  @override
  State<MetricDetailScreen> createState() => _MetricDetailScreenState();
}

class _MetricDetailScreenState extends State<MetricDetailScreen> {
  String _timeframe = '7d';

  List<DateTime> _generateDates(String timeframe) {
    final now = DateTime.now();
    if (timeframe == '24h') {
      return List.generate(24, (i) => now.subtract(Duration(hours: 23 - i)));
    }
    final count = timeframe == '7d' ? 7 : timeframe == '30d' ? 30 : 90;
    return List.generate(count, (i) => now.subtract(Duration(days: count - 1 - i)));
  }

  List<double> _generateSampleData(String timeframe) {
    final rng = <double>[];
    final count = timeframe == '24h' ? 24 : timeframe == '7d' ? 7 : timeframe == '30d' ? 30 : 90;
    for (var i = 0; i < count; i++) {
      // produce a wider spread including negatives for testing
      // values oscillate roughly in range [-30 .. 90]
      rng.add(((i * 13) % 120) - 30 + (i.isEven ? 5 : -3));
    }
    return rng;
  }

  List<double> get _data => _generateSampleData(_timeframe);

  double get _min => _data.reduce((a, b) => a < b ? a : b);
  double get _max => _data.reduce((a, b) => a > b ? a : b);
  double get _avg => _data.reduce((a, b) => a + b) / _data.length;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = widget.color;

    // compute some derived stats
    final first = _data.isNotEmpty ? _data.first : 0.0;
    final last = _data.isNotEmpty ? _data.last : 0.0;
    final changePct = first != 0 ? ((last - first) / first) * 100 : 0.0;
    final peak = _data.isNotEmpty ? _data.reduce((a, b) => a > b ? a : b) : 0.0;
    final lowest = _data.isNotEmpty ? _data.reduce((a, b) => a < b ? a : b) : 0.0;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: defaultPadding * 1.25, horizontal: defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeframe selector + Calendar badge on the same row (shadcn-styled)
              Row(
                children: [
                  _TimeframeButton(label: '24h', selected: _timeframe == '24h', onTap: () => setState(() => _timeframe = '24h')),
                  const SizedBox(width: 8),
                  _TimeframeButton(label: '7d', selected: _timeframe == '7d', onTap: () => setState(() => _timeframe = '7d')),
                  const SizedBox(width: 8),
                  _TimeframeButton(label: '30d', selected: _timeframe == '30d', onTap: () => setState(() => _timeframe = '30d')),
                  const SizedBox(width: 8),
                  _TimeframeButton(label: '90d', selected: _timeframe == '90d', onTap: () => setState(() => _timeframe = '90d')),
                  const SizedBox(width: 12),
                  // Shadcn-styled badge with icon + text
                  ShadBadge(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Theme.of(context).colorScheme.onBackground),
                        const SizedBox(width: 8),
                        Text('Calendar', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => Dialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(defaultPadding),
                            child: SingleCalendar(highlightColor: color),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: defaultPadding),
              // Graph first (expanded)
              SizedBox(
                height: 260,
                child: Card(
                  elevation: 0,
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                    side: BorderSide(color: isDark ? Colors.grey[800]! : Colors.grey[300]!, width: 1),
                  ),
                  child: Padding(
                    // reduced bottom padding so chart labels sit closer to the card edge
                    padding: EdgeInsets.only(left: defaultPadding * 0.5, right: defaultPadding, top: defaultPadding, bottom: defaultPadding + 2),
                    child: _SimpleSparkline(color: color, data: _data, dates: _generateDates(_timeframe)),
                  ),
                ),
              ),
              const SizedBox(height: defaultPadding),

              // Numbers row (Min / Avg / Max)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SummaryTile(label: l10n.minLabel, value: _min.toStringAsFixed(0)),
                  _SummaryTile(label: l10n.avgLabel, value: _avg.toStringAsFixed(1)),
                  _SummaryTile(label: l10n.maxLabel, value: _max.toStringAsFixed(0)),
                ],
              ),
              const SizedBox(height: defaultPadding),

              // Detailed stats (concise list)
              Card(
                elevation: 0,
                color: isDark ? Theme.of(context).cardColor : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                  side: BorderSide(color: isDark ? Colors.grey[800]! : Colors.grey[300]!, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailRow(label: l10n.periodLabel, value: l10n.timeframe30),
                      const SizedBox(height: 8),
                      _DetailRow(label: l10n.changeLabel, value: '${changePct.toStringAsFixed(1)}%'),
                      const SizedBox(height: 8),
                      _DetailRow(label: l10n.peakLabel, value: peak.toStringAsFixed(0)),
                      const SizedBox(height: 8),
                      _DetailRow(label: l10n.lowestLabel, value: lowest.toStringAsFixed(0)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeframeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TimeframeButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? Theme.of(context).colorScheme.primary.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent),
          ),
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _SimpleSparkline extends StatefulWidget {
  final Color color;
  final List<double> data;
  final List<DateTime>? dates;
  const _SimpleSparkline({required this.color, required this.data, this.dates});

  @override
  State<_SimpleSparkline> createState() => _SimpleSparklineState();
}

class _SimpleSparklineState extends State<_SimpleSparkline> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void didUpdateWidget(covariant _SimpleSparkline oldWidget) {
    super.didUpdateWidget(oldWidget);
    // if the data set changes, ensure we stay scrolled to the end (today)
    if (oldWidget.data.length != widget.data.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // fixed readable spacing per point — adjust this for density
    // base left padding before we enforce safe horizontal label padding
    const baseLeftPadding = 14.0; // padding inside chart before first point (inside the scrollable area)
    const stepX = 32.0;
    // fade overlay width (kept in sync with the Positioned fade widgets below)
    const fadeWidth = 18.0;
    // ensure X labels sit clear of the left/right fades by enforcing
    // a minimum horizontal label padding (fade + small margin)
    const xLabelHorizontalPadding = fadeWidth + 12.0;
    final leftPadding = math.max(baseLeftPadding, xLabelHorizontalPadding);

    return SizedBox(
      width: double.infinity,
      child: AspectRatio(
        // increase aspect ratio to reduce rendered chart height inside the card
        aspectRatio: 4,
        child: LayoutBuilder(builder: (context, constraints) {
          final chartHeight = constraints.maxHeight;
          // reserve extra bottom space for X-axis labels so they're not clipped
          // reduce this so labels sit closer to the chart
          const xLabelHeight = 12.0;
          final chartInnerWidth = leftPadding + stepX * (widget.data.length > 1 ? widget.data.length - 1 : 1) + leftPadding;
          final chartWidth = chartInnerWidth; // width of the scrollable chart area

          // scale large values to readable units (K, M, B) so labels don't overflow
          final rawMax = widget.data.isNotEmpty ? widget.data.reduce((a, b) => a > b ? a : b) : 0.0;
          final rawMin = widget.data.isNotEmpty ? widget.data.reduce((a, b) => a < b ? a : b) : 0.0;
          final maxAbs = [rawMax.abs(), rawMin.abs()].reduce((a, b) => a > b ? a : b);
          String valueSuffix = '';
          double valueScale = 1.0;
          if (maxAbs >= 1e9) {
            valueSuffix = 'B';
            valueScale = 1e9;
          } else if (maxAbs >= 1e6) {
            valueSuffix = 'M';
            valueScale = 1e6;
          } else if (maxAbs >= 1e3) {
            valueSuffix = 'K';
            valueScale = 1e3;
          }

          // scaled data used by painter so the visual range matches the scaled labels
          final scaledData = widget.data.map((v) => v / valueScale).toList();

          // compute Y labels based on scaled range; always include 0 in the range
          double scaledMax = scaledData.isNotEmpty ? scaledData.reduce((a, b) => a > b ? a : b) : 0.0;
          double scaledMin = scaledData.isNotEmpty ? scaledData.reduce((a, b) => a < b ? a : b) : 0.0;
          // ensure 0 is visible
          double curMin = math.min(scaledMin, 0.0);
          double curMax = math.max(scaledMax, 0.0);
          double span = (curMax - curMin) == 0 ? 1.0 : (curMax - curMin);
          const gridLines = 6;

          // choose a grid index k where 0 should lie (closest to actual position)
          final t0 = (0 - curMin) / span;
          int k = (t0 * gridLines).round().clamp(0, gridLines);

          // expand span so that when 0 is placed at k/gridLines the range covers rawMin..rawMax
          double spanCandidate = span;
          double targetMin = 0 - (k / gridLines) * spanCandidate;
          double targetMax = targetMin + spanCandidate;
          int iter = 0;
          while ((targetMin > scaledMin || targetMax < scaledMax) && iter < 20) {
            spanCandidate *= 1.15; // grow a bit
            targetMin = 0 - (k / gridLines) * spanCandidate;
            targetMax = targetMin + spanCandidate;
            iter++;
          }

          final finalMin = targetMin;
          final finalMax = targetMax;
          final finalRange = (finalMax - finalMin) == 0 ? 1.0 : (finalMax - finalMin);

          final yLabels = List.generate(gridLines + 1, (gi) {
            final t = gi / gridLines;
            final value = (finalMin + t * finalRange);
            return '${value.toStringAsFixed(0)}$valueSuffix';
          });

          // measure widest label so we can size the left label column without overflow
          // make Y labels a consistent grey (adapts for dark/light themes)
          final labelColor = Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[600];
          final labelStyle = (Theme.of(context).textTheme.bodySmall ?? const TextStyle(fontSize: 12)).copyWith(color: labelColor);
          double maxLabelWidth = 0.0;
          for (var lbl in yLabels) {
            final tp = TextPainter(text: TextSpan(text: lbl, style: labelStyle), textDirection: TextDirection.ltr);
            tp.layout();
            if (tp.width > maxLabelWidth) maxLabelWidth = tp.width;
          }
          // tighten Y-label column so there's less dead space between labels and chart
          final labelArea = (maxLabelWidth + 4).clamp(32.0, 64.0);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: labelArea,
                height: chartHeight,
                child: Stack(
                  children: List.generate(yLabels.length, (gi) {
                    final t = gi / gridLines;
                    final y = chartHeight - t * chartHeight;
                    final lbl = yLabels[gi];
                    final tp = TextPainter(text: TextSpan(text: lbl, style: labelStyle), textDirection: TextDirection.ltr);
                    tp.layout();
                    final topPos = (y - tp.height / 2).clamp(0.0, chartHeight - tp.height);
                    // center label horizontally inside the labelArea (between card border and fade)
                    final leftPos = math.max(0.0, math.min((labelArea - tp.width) / 2, labelArea - tp.width));
                    return Positioned(
                      left: leftPos,
                      top: topPos,
                      child: Text(lbl, style: labelStyle),
                    );
                  }),
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: SizedBox(
                        width: chartWidth,
                        // make the paint area a bit taller so X labels fit inside the canvas
                        height: chartHeight + xLabelHeight,
                        child: CustomPaint(
                          size: Size(chartWidth, chartHeight + xLabelHeight),
                          painter: _SparklinePainter(
                            widget.color,
                            scaledData,
                            Theme.of(context),
                            yMin: finalMin,
                            yMax: finalMax,
                            dates: widget.dates,
                            xLabelHeight: xLabelHeight,
                            leftPadding: leftPadding,
                          ),
                        ),
                      ),
                    ),

                    // non-interactive left-edge fade so chart visually slides under Y labels
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Container(
                          width: fadeWidth,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Theme.of(context).cardColor,
                                Theme.of(context).cardColor.withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // right-edge fade to match left fade, so chart fades into card on both sides
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Container(
                          width: fadeWidth,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Theme.of(context).cardColor.withOpacity(0.0),
                                Theme.of(context).cardColor,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final Color color;
  final List<double> data;
  final ThemeData theme;
  final double yMin;
  final double yMax;
  final List<DateTime>? dates;
  final double xLabelHeight;
  final double leftPadding;
  _SparklinePainter(this.color, this.data, this.theme, {required this.yMin, required this.yMax, this.dates, required this.xLabelHeight, required this.leftPadding});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    if (data.isEmpty) return;

    final gridColor = theme.brightness == Brightness.dark ? Colors.grey[800]! : Colors.grey[300]!;

    // use provided yMin/yMax from parent so labels and drawing align
    final double min = yMin;
    final double max = yMax;
    final range = (max - min) == 0 ? 1 : (max - min);

    final innerWidth = size.width;
    // reserve bottom area inside the canvas for X labels so they're not clipped
    final innerHeight = size.height - xLabelHeight;
    // use leftPadding provided by the parent so drawing aligns with hit areas
    final lp = leftPadding;
    const stepX = 32.0; // match _SimpleSparkline stepX

    // prepare points
    final points = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final dx = lp + stepX * i;
      final normalized = (data[i] - min) / range;
      final dy = innerHeight - normalized * innerHeight;
      points.add(Offset(dx, dy));
    }

    // vertically center the curve within the inner height (remove top/bottom cling)
    final minDy = points.map((p) => p.dy).reduce((a, b) => a < b ? a : b);
    final maxDy = points.map((p) => p.dy).reduce((a, b) => a > b ? a : b);
    final contentHeight = (maxDy - minDy) == 0 ? 1.0 : (maxDy - minDy);
    final vShift = (innerHeight - contentHeight) / 2 - minDy;
    for (var i = 0; i < points.length; i++) {
      points[i] = Offset(points[i].dx, points[i].dy + vShift);
    }

    // grid lines (subtle)
          const gridLines = 6;
    final labelStyle = TextStyle(fontSize: 11, color: theme.textTheme.bodySmall?.color?.withOpacity(0.9));
    final gridPaint = Paint()..color = gridColor.withOpacity(0.5)..strokeWidth = 1;
    for (var gi = 0; gi <= gridLines; gi++) {
      final t = gi / gridLines;
      final y = innerHeight - t * innerHeight;
      // draw grid across full chart inner area
      canvas.drawLine(Offset(0, y), Offset(innerWidth, y), gridPaint);
    }

    // always draw the X-axis baseline (at the bottom of the usable chart area)
    final axisPaint = Paint()..color = gridColor.withOpacity(0.9)..strokeWidth = 1.2;
    canvas.drawLine(Offset(0, innerHeight), Offset(innerWidth, innerHeight), axisPaint);

    // build a smooth path using quadratic beziers
    Path smoothPath = Path();
    if (points.isNotEmpty) {
      smoothPath.moveTo(points[0].dx, points[0].dy);
      for (var i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
        smoothPath.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      }
      // connect to the last point
      final last = points.last;
      smoothPath.lineTo(last.dx, last.dy);
    }

    // draw soft shadow under the line
    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = color.withOpacity(0.12)
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(smoothPath, shadowPaint);

    // fill area under curve with gradient
    final fillPath = Path.from(smoothPath);
    fillPath.lineTo(innerWidth, innerHeight);
    fillPath.lineTo(0, innerHeight);
    fillPath.close();
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color.withOpacity(0.18), color.withOpacity(0.02)],
    ).createShader(Rect.fromLTWH(0, 0, innerWidth, innerHeight));
    final fillPaint = Paint()..shader = shader..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    // draw the main line
    paint
      ..strokeWidth = 3.0
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(smoothPath, paint);

    // draw last point highlight
    if (points.isNotEmpty) {
      final lp = points.last;
      final outer = Paint()..color = color.withOpacity(0.18);
      canvas.drawCircle(lp, 6, outer);
      final inner = Paint()..color = Colors.white;
      canvas.drawCircle(lp, 3.2, inner);
    }

    // draw x-axis ticks and labels: pick up to 6 evenly spaced indices so labels
    // are visible for all ranges (24h, 7d, 30d, 90d)
    final tickPaint = Paint()..color = gridColor.withOpacity(0.7)..strokeWidth = 1;
    final xLabelStyle = TextStyle(fontSize: 11, color: theme.textTheme.bodySmall?.color?.withOpacity(0.8));
    final maxLabels = 6;
    final labelCount = math.max(2, math.min(maxLabels, points.length));
    final stepIdx = (points.length - 1) / (labelCount - 1);
    final indices = List<int>.generate(labelCount, (i) => (i * stepIdx).round().clamp(0, points.length - 1));

    for (var idx in indices) {
      final x = lp + stepX * idx;
      // small tick markers (shorter so labels fit comfortably) drawn inside canvas
      canvas.drawLine(Offset(x, innerHeight), Offset(x, innerHeight + 3), tickPaint);

      // draw X-axis label below the tick inside reserved label area
      String lbl;
      if (dates != null && idx >= 0 && idx < dates!.length) {
        final d = dates![idx];
        // if the provided date range is short (e.g. 24h), show hour labels
        final spanHours = dates!.last.difference(dates!.first).inHours;
        if (spanHours <= 48) {
          // show hour labels like '14:00'
          final hh = d.hour.toString().padLeft(2, '0');
          lbl = '$hh:00';
        } else {
          lbl = '${d.month}/${d.day}';
        }
      } else {
        lbl = (idx + 1).toString();
      }
      final tp = TextPainter(text: TextSpan(text: lbl, style: xLabelStyle), textDirection: TextDirection.ltr);
      tp.layout();
      // place label inside the reserved area (closer to the chart)
      tp.paint(canvas, Offset(x - tp.width / 2, innerHeight + 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Simple calendar widgets added for date / range selection. They rely on
// `ShadCalendar` being available in the project.
// NOTE: Provide a tiny local shim for `ShadCalendar` so the app compiles
// even if the external package isn't yet added. Remove these shims when
// using the real `ShadCalendar` package.
enum ShadCalendarCaptionLayout { dropdownYears }

/// Shadcn-styled calendar wrapper. Uses [CalendarDatePicker] under the hood
/// but applies shadcn tokens (rounded card, soft background) so it looks
/// consistent with the rest of the UI. Supports a simple `.range` factory
/// which currently shows a placeholder; replace with a full range-picker if
/// you add a dedicated range calendar package.
class ShadCalendar extends StatelessWidget {
  final DateTime? selected;
  final DateTime? initialDate;
  final DateTime? fromMonth;
  final DateTime? toMonth;
  final ShadCalendarCaptionLayout? captionLayout;
  final Color? highlightColor;
  final ValueChanged<DateTime>? onDateChanged;

  const ShadCalendar({super.key, this.selected, this.initialDate, this.fromMonth, this.toMonth, this.captionLayout, this.highlightColor, this.onDateChanged});

  const ShadCalendar.range({super.key, required int min, required int max})
      : selected = null,
        initialDate = null,
        fromMonth = null,
        toMonth = null,
        captionLayout = null,
        highlightColor = null,
        onDateChanged = null;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bg = Theme.of(context).cardColor;
    final border = brightness == Brightness.dark ? Colors.grey[700]! : Colors.grey[300]!;
    final initial = initialDate ?? selected ?? DateTime.now();
    // ensure the date bounds include the selected date to avoid CalendarDatePicker assertion
    DateTime firstDateFinal = fromMonth ?? DateTime(initial.year - 1);
    if (selected != null && selected!.isBefore(firstDateFinal)) {
      firstDateFinal = DateTime(selected!.year - 1);
    }
    DateTime lastDateFinal = toMonth ?? DateTime(initial.year, 12, 31);
    if (selected != null && selected!.isAfter(lastDateFinal)) {
      lastDateFinal = DateTime(selected!.year, 12, 31);
    }
    // If the consumer used the `.range` constructor we show a compact
    // placeholder for now — the real range UI can be implemented later.
    final isRange = selected == null && fromMonth == null && toMonth == null;
    if (isRange) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: bg),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Select range', style: Theme.of(context).textTheme.titleMedium),
          SizedBox(height: defaultPadding),
          Text('Range picker not yet implemented', style: Theme.of(context).textTheme.bodySmall),
        ]),
      );
    }

    // Single-date calendar
    // wrap the vendored `CustomizableCalendar` in a Theme that applies the highlight color
    final effectivePrimary = highlightColor ?? Theme.of(context).colorScheme.primary;
    final effectiveColorScheme = Theme.of(context).colorScheme.copyWith(primary: effectivePrimary, onPrimary: Colors.white);

    // Return only the custom calendar grid (no Material header, no translation/overlay).
    // The parent (`SingleCalendar`) supplies a custom header above this widget
    // and buttons below it, so we keep this widget lean and flexible.
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: bg),
      child: Theme(
        data: Theme.of(context).copyWith(colorScheme: effectiveColorScheme),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: CustomizableCalendar(
              initialDate: initial,
              firstDate: firstDateFinal,
              lastDate: lastDateFinal,
              onDateChanged: onDateChanged,
              highlightColor: effectivePrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class SingleCalendar extends StatefulWidget {
  final Color? highlightColor;
  const SingleCalendar({super.key, this.highlightColor});

  @override
  State<SingleCalendar> createState() => _SingleCalendarState();
}

class _SingleCalendarState extends State<SingleCalendar> {
  final today = DateTime.now();
  late DateTime _selected = today;
  // visible month controls which month grid is shown — selection only set when user taps
  late DateTime _visibleMonth = DateTime(today.year, today.month, 1);

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  List<String> _shortMonthNames(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    // DateFormat.MMM gives abbreviated month names for the locale
    return List.generate(12, (i) => intl.DateFormat.MMM(locale).format(DateTime(2000, i + 1)));
  }

  @override
  Widget build(BuildContext context) {
    const double sectionGap = 12.0;
    const double calendarHeight = 260.0;

    return SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // custom shadcn-styled header: arrows + month/year centered
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    setState(() {
                      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.18)),
                    ),
                    child: Icon(Icons.chevron_left, size: 20, color: Colors.black),
                  ),
                ),
              ),
              // month and year are clickable to open pickers
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final picked = await _showMonthPicker(context);
                      if (picked != null) {
                        setState(() {
                          _visibleMonth = DateTime(_visibleMonth.year, picked, 1);
                        });
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Text(_capitalize(_shortMonthNames(context)[_visibleMonth.month - 1]), style: Theme.of(context).textTheme.titleMedium),
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      final picked = await _showYearPicker(context);
                      if (picked != null) {
                        setState(() {
                          _visibleMonth = DateTime(picked, _visibleMonth.month, 1);
                        });
                      }
                    },
                      child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Text('${_visibleMonth.year}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    setState(() {
                      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.18)),
                    ),
                    child: Icon(Icons.chevron_right, size: 20, color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: sectionGap),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) {
              return SlideTransition(
                position: Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: SizedBox(
              height: calendarHeight,
              child: ShadCalendar(
              key: ValueKey('${_visibleMonth.year}-${_visibleMonth.month}'),
              selected: _selected,
              fromMonth: DateTime(today.year - 1),
              toMonth: DateTime(today.year, 12),
              highlightColor: widget.highlightColor,
              initialDate: DateTime(_visibleMonth.year, _visibleMonth.month, 1),
              onDateChanged: (d) => setState(() {
                _selected = d;
                _visibleMonth = DateTime(d.year, d.month, 1);
              }),
              ),
            ),
          ),
          SizedBox(height: sectionGap),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 80,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    // 🚫 remove Material ripple / animation
                    splashFactory: NoSplash.splashFactory,
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,

                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),

                        // slightly lighter grey border (less dark)
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                          width: 1.2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context)!.cancel,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            // ⬛ darker text
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey.shade200
                              : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 68,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.of(context).pop(_selected),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(child: Text('OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<int?> _showYearPicker(BuildContext ctx) {
    final start = today.year - 5;
    final end = today.year; // do not allow future years
    final l10n = AppLocalizations.of(ctx)!;
    return showDialog<int>(
      context: ctx,
      builder: (c) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 200,
          height: 320,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Padding(
            padding: EdgeInsets.all(defaultPadding),
            child: Column(
              children: [
                Text(l10n.selectYear, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                // Grid of years (3 columns) to match the month picker layout
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.6,
                  children: List.generate(end - start + 1, (i) {
                    final year = start + i;
                    final enabled = year <= today.year; // historic only
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: enabled ? () => Navigator.of(context).pop(year) : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Center(
                            child: Text(
                              year.toString(),
                              style: TextStyle(color: enabled ? Colors.black87 : Colors.black26),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<int?> _showMonthPicker(BuildContext ctx) {
    final l10n = AppLocalizations.of(ctx)!;
    return showDialog<int>(
      context: ctx,
      builder: (c) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Padding(
            padding: EdgeInsets.all(defaultPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.selectMonth, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  // slightly taller cells so text isn't clipped after modal height changes
                  childAspectRatio: 1.6,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: List.generate(12, (i) {
                    final m = i + 1;
                    // only allow historic months (no future month in current year)
                    final monthCandidate = DateTime(_visibleMonth.year, m, 1);
                    final allowedCutoff = DateTime(today.year, today.month, 1);
                    final enabled = !monthCandidate.isAfter(allowedCutoff);
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: enabled ? () => Navigator.of(context).pop(m) : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Center(
                            child: Text(
                              _capitalize(_shortMonthNames(context)[i]),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: enabled ? Colors.black87 : Colors.black26),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RangeCalendar extends StatelessWidget {
  const RangeCalendar({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShadCalendar.range(
      min: 2,
      max: 5,
    );
  }
}

// Example usages (optional):
// ShadCalendar(
//   captionLayout: ShadCalendarCaptionLayout.dropdownYears,
// );
// ShadCalendar(
//   captionLayout: ShadCalendarCaptionLayout.dropdownYears,
// );
