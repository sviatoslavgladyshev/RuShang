import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';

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
              // Timeframe selector
              Row(
                children: [
                  _TimeframeButton(label: '24h', selected: _timeframe == '24h', onTap: () => setState(() => _timeframe = '24h')),
                  const SizedBox(width: 8),
                  _TimeframeButton(label: '7d', selected: _timeframe == '7d', onTap: () => setState(() => _timeframe = '7d')),
                  const SizedBox(width: 8),
                  _TimeframeButton(label: '30d', selected: _timeframe == '30d', onTap: () => setState(() => _timeframe = '30d')),
                  const SizedBox(width: 8),
                  _TimeframeButton(label: '90d', selected: _timeframe == '90d', onTap: () => setState(() => _timeframe = '90d')),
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

class _SimpleSparkline extends StatelessWidget {
  final Color color;
  final List<double> data;
  final List<DateTime>? dates;
  const _SimpleSparkline({required this.color, required this.data, this.dates});

  @override
  Widget build(BuildContext context) {
    // fixed readable spacing per point — adjust this for density
    // increase left padding so X-axis labels don't butt up against Y labels
    final leftPadding = 14.0; // padding inside chart before first point (inside the scrollable area)
    const stepX = 32.0;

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
          final chartInnerWidth = leftPadding + stepX * (data.length > 1 ? data.length - 1 : 1) + leftPadding;
          final chartWidth = chartInnerWidth; // width of the scrollable chart area

          // scale large values to readable units (K, M, B) so labels don't overflow
          final rawMax = data.isNotEmpty ? data.reduce((a, b) => a > b ? a : b) : 0.0;
          final rawMin = data.isNotEmpty ? data.reduce((a, b) => a < b ? a : b) : 0.0;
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
          final scaledData = data.map((v) => v / valueScale).toList();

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
          final labelArea = (maxLabelWidth + 6).clamp(36.0, 88.0);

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
                    return Positioned(
                      left: 4,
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
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: SizedBox(
                        width: chartWidth,
                        // make the paint area a bit taller so X labels fit inside the canvas
                        height: chartHeight + xLabelHeight,
                        child: CustomPaint(
                          size: Size(chartWidth, chartHeight + xLabelHeight),
                          painter: _SparklinePainter(
                            color,
                            scaledData,
                            Theme.of(context),
                            yMin: finalMin,
                            yMax: finalMax,
                            dates: dates,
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
                          width: 18,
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
