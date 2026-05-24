import 'dart:math' as math;
import 'dart:ui'; // Required for PathMetrics
import 'package:intl/intl.dart' as intl;
import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/metric_calendar.dart';
import 'package:expandly/components/time_frame_button.dart';

// --- HELPERS ---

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

// --- MAIN SCREEN ---

class MetricDetailScreen extends StatefulWidget {
  final String title;
  final String value;
  final Color color;

  const MetricDetailScreen(
      {super.key,
      required this.title,
      required this.value,
      required this.color});

  @override
  State<MetricDetailScreen> createState() => _MetricDetailScreenState();
}

class _MetricDetailScreenState extends State<MetricDetailScreen> {
  String _timeframe = '24h';
  bool _chartLoading = false;

  DateTime? _customStart;
  DateTime? _customEnd;

  void _setTimeframe(String tf) {
    if (tf == _timeframe) return;
    setState(() {
      _timeframe = tf;
      _chartLoading = true;
      _customStart = null;
      _customEnd = null;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _chartLoading = false;
      });
    });
  }

  List<DateTime> _generateDates(String timeframe) {
    if (timeframe == 'Custom' && _customStart != null) {
      final start = _customStart!;
      final end = _customEnd ?? start;
      final days = end.difference(start).inDays + 1;
      return List.generate(days, (i) => start.add(Duration(days: i)));
    }

    final now = DateTime.now();
    if (timeframe == '24h') {
      return List.generate(24, (i) => now.subtract(Duration(hours: 23 - i)));
    }
    if (timeframe == '7d') {
      return List.generate(
          12, (i) => now.subtract(Duration(days: (12 - 1 - i) * 7)));
    }
    if (timeframe == '30d') {
      return List.generate(30, (i) => now.subtract(Duration(days: 29 - i)));
    }
    return List.generate(90, (i) => now.subtract(Duration(days: 89 - i)));
  }

  List<double> _generateSampleData(String timeframe) {
    int count;
    if (timeframe == 'Custom' && _customStart != null) {
      final end = _customEnd ?? _customStart!;
      count = end.difference(_customStart!).inDays + 1;
      if (count < 1) count = 1;
    } else {
      switch (timeframe) {
        case '24h':
          count = 24;
          break;
        case '7d':
          count = 12;
          break;
        case '30d':
          count = 30;
          break;
        default:
          count = 90;
          break;
      }
    }

    final rng = <double>[];
    for (var i = 0; i < count; i++) {
      rng.add(((i * 13) % 120) - 30 + (i.isEven ? 5 : -3));
    }
    return rng;
  }

  List<double> get _data => _generateSampleData(_timeframe);
  List<DateTime> get _dates => _generateDates(_timeframe);

  double get _min => _data.isEmpty ? 0 : _data.reduce(math.min);
  double get _max => _data.isEmpty ? 0 : _data.reduce(math.max);
  double get _avg =>
      _data.isEmpty ? 0 : _data.reduce((a, b) => a + b) / _data.length;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = widget.color;

    final first = _data.isNotEmpty ? _data.first : 0.0;
    final changePct = first != 0 ? ((_data.last - first) / first) * 100 : 0.0;

    String calendarLabel = l10n.calendar;
    if (_timeframe == 'Custom' && _customStart != null) {
      final df = intl.DateFormat('MMM d');
      if (_customEnd != null && _customEnd != _customStart) {
        calendarLabel =
            '${df.format(_customStart!)} - ${df.format(_customEnd!)}';
      } else {
        calendarLabel = df.format(_customStart!);
      }
    }

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(
          widget.title,
          style:
              Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16),
        ),
      ),
      useSafeArea: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER ---
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        TimeframeButton(
                            label: '24h',
                            selected: _timeframe == '24h',
                            onTap: () => _setTimeframe('24h')),
                        const SizedBox(width: 8),
                        TimeframeButton(
                            label: '7d',
                            selected: _timeframe == '7d',
                            onTap: () => _setTimeframe('7d')),
                        const SizedBox(width: 8),
                        TimeframeButton(
                            label: '30d',
                            selected: _timeframe == '30d',
                            onTap: () => _setTimeframe('30d')),
                        const SizedBox(width: 8),
                        TimeframeButton(
                            label: '90d',
                            selected: _timeframe == '90d',
                            onTap: () => _setTimeframe('90d')),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // --- CALENDAR BADGE ---
                ShadBadge(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color:
                          _timeframe == 'Custom' ? widget.color : Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 14, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          calendarLabel,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  onTap: () async {
                    final result = await showGeneralDialog(
                      context: context,
                      barrierDismissible: true,
                      barrierLabel: l10n.calendar,
                      barrierColor: Colors.black54,
                      transitionDuration: const Duration(milliseconds: 240),
                      pageBuilder: (ctx, a1, a2) {
                        return Center(
                          child: MetricCalendar(
                            startDate: _customStart,
                            endDate: _customEnd,
                          ),
                        );
                      },
                      transitionBuilder:
                          (ctx, animation, secondaryAnimation, child) {
                        final curved = CurvedAnimation(
                            parent: animation, curve: Curves.easeOutCubic);
                        return FadeTransition(
                          opacity: curved,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.96, end: 1.0)
                                .animate(curved),
                            child: child,
                          ),
                        );
                      },
                    );

                    if (result != null && result is List<DateTime>) {
                      setState(() {
                        _customStart = result[0];
                        _customEnd =
                            (result.length > 1) ? result[1] : result[0];
                        _timeframe = 'Custom';
                        _chartLoading = true;
                      });
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (mounted) setState(() => _chartLoading = false);
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),

            // --- CHART ---
            SizedBox(
              height: 260,
              child: AppCard(
                color: isDark ? Theme.of(context).cardColor : Colors.white,
                borderRadius: defaultBorderRadious,
                border: Border.all(
                    color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                    width: 1),
                boxShadow: const [],
                padding: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: defaultPadding * 0.5,
                      right: defaultPadding,
                      top: defaultPadding + 2,
                      bottom: defaultPadding + 2),
                  child: SimpleSparkline(
                    color: color,
                    data: _data,
                    dates: _dates,
                    timeframe: _timeframe,
                    showSkeleton: _chartLoading,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- STATS GRID ---
            // Clean, separate cards without heavy borders
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: l10n.minLabel,
                    value: _min.toStringAsFixed(0),
                    icon: Icons.arrow_downward,
                    iconColor: Colors.red[300],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: l10n.avgLabel,
                    value: _avg.toStringAsFixed(1),
                    icon: Icons.functions,
                    iconColor: Colors.blue[300],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: l10n.maxLabel,
                    value: _max.toStringAsFixed(0),
                    icon: Icons.arrow_upward,
                    iconColor: Colors.black,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --- DETAILS LIST ---
            // Continuous container with invisible/subtle separators
            _ShadcnContainer(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _DetailRowItem(
                    label: l10n.periodLabel,
                    value: _timeframe == 'Custom' ? 'Custom Range' : _timeframe,
                    icon: Icons.calendar_today_rounded,
                    iconBg: Colors.orange.withValues(alpha: 0.1),
                    iconColor: Colors.orange[700],
                  ),
                  _CustomDivider(),
                  _DetailRowItem(
                    label: l10n.changeLabel,
                    value:
                        '${changePct > 0 ? '+' : ''}${changePct.toStringAsFixed(1)}%',
                    icon: Icons.show_chart_rounded,
                    iconBg: (changePct >= 0 ? Colors.black : Colors.red)
                        .withValues(alpha: 0.1),
                    iconColor: changePct >= 0 ? Colors.black : Colors.red[700],
                    valueColor: changePct >= 0 ? Colors.black : Colors.red[600],
                  ),
                  _CustomDivider(),
                  _DetailRowItem(
                    label: l10n.peakLabel,
                    value: _max.toStringAsFixed(0),
                    icon: Icons.vertical_align_top_rounded,
                    iconBg: Colors.blue.withValues(alpha: 0.1),
                    iconColor: Colors.blue[700],
                  ),
                  _CustomDivider(),
                  _DetailRowItem(
                    label: l10n.lowestLabel,
                    value: _min.toStringAsFixed(0),
                    icon: Icons.vertical_align_bottom_rounded,
                    iconBg: Colors.purple.withValues(alpha: 0.1),
                    iconColor: Colors.purple[700],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- WIDGETS ---

class _CustomDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppDivider(
      thickness: 1,
      color:
          isDark ? Colors.grey[800]!.withValues(alpha: 0.5) : Colors.grey[100],
      indent: 56,
    );
  }
}

class _ShadcnContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _ShadcnContainer({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(16), // Softer corners
        border:
            Border.all(color: isDark ? Colors.grey[800]! : Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;

  const _StatCard(
      {required this.label, required this.value, this.icon, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: isDark ? Colors.grey[800]! : Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: iconColor ?? Colors.grey),
                const SizedBox(width: 6),
              ],
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRowItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;
  final Color? iconBg;
  final Color? iconColor;

  const _DetailRowItem({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
    this.iconBg,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = Theme.of(context).textTheme.bodySmall?.color;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          // Styled Icon Container
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg ?? (isDark ? Colors.grey[800] : Colors.grey[100]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor ?? mutedColor),
          ),
          const SizedBox(width: 16),
          // Label
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[300] : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          // Value
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: valueColor ?? (isDark ? Colors.white : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

// --- SPARKLINE (Unchanged) ---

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
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart);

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
    if (!widget.showSkeleton &&
        (oldWidget.data != widget.data ||
            oldWidget.timeframe != widget.timeframe)) {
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
            finalStepX =
                (availableWidth - (leftPadding * 2)) / math.max(1, count - 1);
          } else {
            finalChartWidth = scrollableContentWidth;
            finalStepX = baseStepX;
          }

          final rawMax =
              widget.data.isNotEmpty ? widget.data.reduce(math.max) : 0.0;
          final rawMin =
              widget.data.isNotEmpty ? widget.data.reduce(math.min) : 0.0;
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
          double scaledMax =
              scaledData.isNotEmpty ? scaledData.reduce(math.max) : 0.0;
          double scaledMin =
              scaledData.isNotEmpty ? scaledData.reduce(math.min) : 0.0;

          double curMin = math.min(scaledMin, 0.0);
          double curMax = math.max(scaledMax, 0.0);
          if (curMax == 0 && curMin == 0) curMax = 10;

          double rangeSpan = curMax - curMin;
          if (rangeSpan == 0) rangeSpan = 1.0;

          double topPaddingBuffer = rangeSpan * 0.18;
          double targetMax = curMax + topPaddingBuffer;
          double targetMin = curMin;

          const gridLines = 5;
          final finalMin = targetMin;
          final finalMax = targetMax;
          final finalRange =
              (finalMax - finalMin) == 0 ? 1.0 : (finalMax - finalMin);

          final yLabels = List.generate(gridLines + 1, (gi) {
            final t = gi / gridLines;
            final value = (finalMin + t * finalRange);
            return '${value.toStringAsFixed(0)}$valueSuffix';
          });

          final labelColor = Theme.of(context).brightness == Brightness.dark
              ? Colors.grey[400]
              : Colors.grey[600];
          final labelStyle = (Theme.of(context).textTheme.bodySmall ??
                  const TextStyle(fontSize: 12))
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
                    final leftPos =
                        math.max(0.0, yLabelAreaWidth - tp.width - 4);
                    return Positioned(
                        left: leftPos,
                        top: topPos,
                        child: Text(lbl, style: labelStyle));
                  }),
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: scrollableContentWidth > availableWidth,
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
                                Theme.of(context)
                                    .cardColor
                                    .withValues(alpha: 0.0)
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
                                Theme.of(context)
                                    .cardColor
                                    .withValues(alpha: 0.0),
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

    final gridColor = theme.brightness == Brightness.dark
        ? Colors.grey[800]!
        : Colors.grey[300]!;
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
          color: theme.textTheme.bodySmall?.color
              ?.withValues(alpha: 0.8 * labelOpacity));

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
    final gridColor = theme.brightness == Brightness.dark
        ? Colors.grey[800]!
        : Colors.grey[300]!;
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
