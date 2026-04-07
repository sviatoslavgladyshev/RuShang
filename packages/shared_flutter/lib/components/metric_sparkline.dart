import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

// --- HELPERS (Global or Static) ---

List<int> computeLabelIndices(int dataLength, int maxLabels) {
  if (dataLength == 0) return [];
  if (dataLength <= maxLabels) return List.generate(dataLength, (i) => i);

  final List<int> indices = [];
  double step = (dataLength - 1) / (maxLabels - 1);
  for (int i = 0; i < maxLabels; i++) {
    indices.add((i * step).round().clamp(0, dataLength - 1));
  }
  return indices.toSet().toList()..sort();
}

String formatDateLabel(DateTime date, String timeframe) {
  if (timeframe == '24h') {
    return intl.DateFormat('HH:mm').format(date);
  }
  return intl.DateFormat('d MMM').format(date);
}

class SimpleSparkline extends StatefulWidget {
  final Color color;
  final List<double> data;
  final List<DateTime>? dates;
  final String timeframe;
  final bool showSkeleton;

  const SimpleSparkline({
    super.key,
    required this.color,
    required this.data,
    this.dates,
    required this.timeframe,
    this.showSkeleton = false,
  });

  @override
  State<SimpleSparkline> createState() => _SimpleSparklineState();
}

class _SimpleSparklineState extends State<SimpleSparkline>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart);

    if (!widget.showSkeleton) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant SimpleSparkline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showSkeleton && !widget.showSkeleton) {
      _controller.reset();
      _controller.forward();
    }
    if (!widget.showSkeleton && oldWidget.data != widget.data) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const baseStepX = 32.0;
    const fadeWidth = 18.0;
    const xLabelHorizontalPadding = fadeWidth + 6.0;
    final leftPadding = math.max(14.0, xLabelHorizontalPadding);

    return SizedBox(
      width: double.infinity,
      child: AspectRatio(
        aspectRatio: 4,
        child: LayoutBuilder(builder: (context, constraints) {
          final chartHeight = constraints.maxHeight;
          const xLabelHeight = 16.0;
          final availableWidth = constraints.maxWidth;
          final count = widget.data.length > 1 ? widget.data.length : 1;

          final double scrollableContentWidth =
              leftPadding + (baseStepX * (count - 1)) + leftPadding;

          double finalChartWidth;
          double finalStepX;

          if (scrollableContentWidth < availableWidth) {
            finalChartWidth = availableWidth;
            finalStepX = (availableWidth - (leftPadding * 2)) / math.max(1, count - 1);
          } else {
            finalChartWidth = scrollableContentWidth;
            finalStepX = baseStepX;
          }

          final rawMax = widget.data.isNotEmpty ? widget.data.reduce(math.max) : 0.0;
          final rawMin = widget.data.isNotEmpty ? widget.data.reduce(math.min) : 0.0;
          final maxAbs = [rawMax.abs(), rawMin.abs()].reduce(math.max);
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

          final scaledData = widget.data.map((v) => v / valueScale).toList();
          double scaledMax = scaledData.isNotEmpty ? scaledData.reduce(math.max) : 0.0;
          double scaledMin = scaledData.isNotEmpty ? scaledData.reduce(math.min) : 0.0;
          double curMin = math.min(scaledMin, 0.0);
          double curMax = math.max(scaledMax, 0.0);

          double rangeSpan = curMax - curMin;
          if (rangeSpan == 0) rangeSpan = 1.0;

          double topPaddingBuffer = rangeSpan * 0.18;
          double targetMax = curMax + topPaddingBuffer;
          double targetMin = curMin;

          const gridLines = 5;
          final finalMin = targetMin;
          final finalMax = targetMax;
          final finalRange = (finalMax - finalMin) == 0 ? 1.0 : (finalMax - finalMin);

          final yLabels = List.generate(gridLines + 1, (gi) {
            final t = gi / gridLines;
            final value = (finalMin + t * finalRange);
            return '${value.toStringAsFixed(0)}$valueSuffix';
          });

          final labelColor = Theme.of(context).brightness == Brightness.dark
              ? Colors.grey[400]
              : Colors.grey[600];
          final labelStyle =
              (Theme.of(context).textTheme.bodySmall ?? const TextStyle(fontSize: 12))
                  .copyWith(color: labelColor);

          double maxLabelWidth = 0.0;
          for (var lbl in yLabels) {
            final tp = TextPainter(
                text: TextSpan(text: lbl, style: labelStyle),
                textDirection: TextDirection.ltr);
            tp.layout();
            if (tp.width > maxLabelWidth) maxLabelWidth = tp.width;
          }
          final yLabelAreaWidth = (maxLabelWidth + 6).clamp(32.0, 64.0);

          final int dynamicLabelCount =
              (finalChartWidth / 70).floor().clamp(2, widget.data.length);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: yLabelAreaWidth,
                height: chartHeight,
                child: Stack(
                  children: List.generate(yLabels.length, (gi) {
                    final t = gi / gridLines;
                    final y = chartHeight - t * chartHeight;
                    final lbl = yLabels[gi];
                    final tp = TextPainter(
                        text: TextSpan(text: lbl, style: labelStyle),
                        textDirection: TextDirection.ltr);
                    tp.layout();
                    final topPos =
                        (y - tp.height / 2).clamp(0.0, chartHeight - tp.height);
                    final leftPos = math.max(0.0, yLabelAreaWidth - tp.width - 4);
                    return Positioned(
                        left: leftPos, top: topPos, child: Text(lbl, style: labelStyle));
                  }),
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      physics: const BouncingScrollPhysics(),
                      child: AnimatedBuilder(
                          animation: _animation,
                          builder: (context, child) {
                            return SizedBox(
                              width: finalChartWidth,
                              height: chartHeight + xLabelHeight,
                              child: CustomPaint(
                                painter: _SparklinePainter(
                                  widget.color,
                                  scaledData,
                                  Theme.of(context),
                                  yMin: finalMin,
                                  yMax: finalMax,
                                  dates: widget.dates,
                                  timeframe: widget.timeframe,
                                  xLabelHeight: xLabelHeight,
                                  leftPadding: leftPadding,
                                  stepX: finalStepX,
                                  labelCount: dynamicLabelCount,
                                  progress: _animation.value,
                                ),
                              ),
                            );
                          }),
                    ),
                    if (widget.showSkeleton)
                      Positioned.fill(
                        child: Container(
                          color: Theme.of(context).cardColor,
                          child: CustomPaint(
                            painter: _SkeletonGridPainter(
                              theme: Theme.of(context),
                              gridLines: gridLines,
                              xLabelHeight: xLabelHeight,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Container(
                          width: fadeWidth,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).cardColor,
                                Theme.of(context).cardColor.withValues(alpha: 0.0)
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Container(
                          width: fadeWidth,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).cardColor.withValues(alpha: 0.0),
                                Theme.of(context).cardColor
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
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
  final String timeframe;
  final double xLabelHeight;
  final double leftPadding;
  final double stepX;
  final int labelCount;
  final double progress;

  _SparklinePainter(this.color, this.data, this.theme,
      {required this.yMin,
      required this.yMax,
      this.dates,
      required this.timeframe,
      required this.xLabelHeight,
      required this.leftPadding,
      required this.stepX,
      required this.labelCount,
      required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final gridColor =
        theme.brightness == Brightness.dark ? Colors.grey[800]! : Colors.grey[300]!;
    final range = (yMax - yMin) == 0 ? 1 : (yMax - yMin);
    final innerHeight = size.height - xLabelHeight;

    final points = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final dx = leftPadding + stepX * i;
      final normalized = (data[i] - yMin) / range;
      final dy = innerHeight - normalized * innerHeight;
      points.add(Offset(dx, dy));
    }

    const gridLines = 5;
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var gi = 0; gi <= gridLines; gi++) {
      final t = gi / gridLines;
      final y = innerHeight - t * innerHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final axisPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.9)
      ..strokeWidth = 1.2;
    canvas.drawLine(
        Offset(0, innerHeight), Offset(size.width, innerHeight), axisPaint);

    if (points.isNotEmpty) {
      Path fullPath = Path();
      fullPath.moveTo(points[0].dx, points[0].dy);
      for (var i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
        fullPath.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      }
      fullPath.lineTo(points.last.dx, points.last.dy);

      PathMetrics pathMetrics = fullPath.computeMetrics();
      Path animatedPath = Path();

      for (PathMetric metric in pathMetrics) {
        animatedPath.addPath(
          metric.extractPath(0.0, metric.length * progress),
          Offset.zero,
        );
      }

      final shadowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = color.withValues(alpha: 0.12)
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawPath(animatedPath, shadowPaint);
      canvas.drawPath(animatedPath, paint);

      if (progress > 0.01) {
        final metric = fullPath.computeMetrics().first;
        final tangent = metric.getTangentForOffset(metric.length * progress);
        if (tangent != null) {
          final lastPt = tangent.position;
          final outer = Paint()..color = color.withValues(alpha: 0.18);
          canvas.drawCircle(lastPt, 6, outer);
          final inner = Paint()..color = Colors.white;
          canvas.drawCircle(lastPt, 3.2, inner);
        }
      }
    }

    final labelOpacity = (progress - 0.5).clamp(0.0, 0.5) * 2;
    if (labelOpacity > 0) {
      final labelIndices = computeLabelIndices(data.length, labelCount);
      final tickPaint = Paint()
        ..color = gridColor.withValues(alpha: 0.7 * labelOpacity)
        ..strokeWidth = 1;
      final xLabelStyle = TextStyle(
          fontSize: 10,
          color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.8 * labelOpacity));

      for (final idx in labelIndices) {
        final x = leftPadding + stepX * idx;
        canvas.drawLine(
            Offset(x, innerHeight), Offset(x, innerHeight + 3), tickPaint);

        String lbl;
        if (dates != null && idx >= 0 && idx < dates!.length) {
          lbl = formatDateLabel(dates![idx], timeframe);
        } else {
          lbl = (idx + 1).toString();
        }

        final tp = TextPainter(
            text: TextSpan(text: lbl, style: xLabelStyle),
            textDirection: TextDirection.ltr);
        tp.layout();
        tp.paint(canvas, Offset(x - tp.width / 2, innerHeight + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.data != data;
  }
}

class _SkeletonGridPainter extends CustomPainter {
  final ThemeData theme;
  final int gridLines;
  final double xLabelHeight;

  _SkeletonGridPainter(
      {required this.theme, this.gridLines = 5, required this.xLabelHeight});

  @override
  void paint(Canvas canvas, Size size) {
    final gridColor =
        theme.brightness == Brightness.dark ? Colors.grey[800]! : Colors.grey[300]!;
    final paint = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    final innerHeight = size.height - xLabelHeight;

    for (int i = 0; i <= gridLines; i++) {
      final t = i / gridLines;
      final y = innerHeight - t * innerHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final basePaint = Paint()
      ..color = gridColor.withValues(alpha: 0.8)
      ..strokeWidth = 1.2;
    canvas.drawLine(
        Offset(0, innerHeight), Offset(size.width, innerHeight), basePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}