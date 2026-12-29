import 'dart:math' as math;

import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'atoms.dart';
import 'look.dart';

String _formatCompactNumber(double value) {
  final abs = value.abs();
  if (abs >= 1000000) {
    final v = value / 1000000;
    return '${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1)}M';
  }
  if (abs >= 1000) {
    final v = value / 1000;
    return '${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1)}k';
  }
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toStringAsFixed(1);
}

@immutable
class DsLinePoint {
  const DsLinePoint(this.x, this.y, {this.label});

  final double x;
  final double y;
  final String? label;
}

class DsLineChart extends StatelessWidget {
  const DsLineChart({
    super.key,
    required this.points,
    this.height = 220,
    this.tone = DsTone.primary,
    this.xLabels,
    this.valuePrefix = '',
    this.valueSuffix = '',
    this.showDots = true,
    this.showArea = true,
  });

  final List<DsLinePoint> points;
  final double height;
  final DsTone tone;
  final List<String>? xLabels;
  final String valuePrefix;
  final String valueSuffix;
  final bool showDots;
  final bool showArea;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _LineChartPainter(
          points: points,
          xLabels: xLabels,
          valuePrefix: valuePrefix,
          valueSuffix: valueSuffix,
          line: paint.tone(tone),
          surface: paint.colors.surface,
          grid: paint.colors.border,
          labelColor: paint.colors.muted,
          stroke: paint.colors.isHighContrast ? 3 : 2.5,
          showDots: showDots,
          showArea: showArea,
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.xLabels,
    required this.valuePrefix,
    required this.valueSuffix,
    required this.line,
    required this.surface,
    required this.grid,
    required this.labelColor,
    required this.stroke,
    required this.showDots,
    required this.showArea,
  });

  final List<DsLinePoint> points;
  final List<String>? xLabels;
  final String valuePrefix;
  final String valueSuffix;
  final Color line;
  final Color surface;
  final Color grid;
  final Color labelColor;
  final double stroke;
  final bool showDots;
  final bool showArea;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const leftGutter = 44.0;
    const rightGutter = 12.0;
    const topGutter = 14.0;
    const bottomGutter = 28.0;

    final plotWidth = math.max(1.0, size.width - leftGutter - rightGutter);
    final plotHeight = math.max(1.0, size.height - topGutter - bottomGutter);
    final plotRect = Rect.fromLTWH(leftGutter, topGutter, plotWidth, plotHeight);

    final rawMinY = points.map((p) => p.y).reduce(math.min);
    final rawMaxY = points.map((p) => p.y).reduce(math.max);
    final minY = rawMinY > 0 ? 0.0 : rawMinY;
    final maxY = rawMaxY == minY ? minY + 10 : rawMaxY * 1.1;
    final dy = maxY - minY;

    final gridPaint = Paint()
      ..color = grid.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    const ticks = 4;
    for (var i = 0; i <= ticks; i++) {
      final frac = i / ticks;
      final y = plotRect.top + plotHeight * frac;
      _drawDashedLine(canvas, Offset(plotRect.left, y), Offset(plotRect.right, y), gridPaint);

      if (i == 0 || i == 2 || i == ticks) {
        final tickVal = maxY - dy * frac;
        final text = '$valuePrefix${_formatCompactNumber(tickVal)}$valueSuffix';
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.w500),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: leftGutter - 8);
        tp.paint(canvas, Offset(leftGutter - tp.width - 8, y - tp.height / 2));
      }
    }

    if (points.length < 2) return;

    final minX = points.map((p) => p.x).reduce(math.min);
    final maxX = points.map((p) => p.x).reduce(math.max);
    final dx = (maxX - minX).abs() < 0.0001 ? 1.0 : maxX - minX;

    final coords = <Offset>[
      for (final p in points)
        Offset(
          plotRect.left + ((p.x - minX) / dx) * plotWidth,
          plotRect.bottom - ((p.y - minY) / dy) * plotHeight,
        ),
    ];

    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 1; i < coords.length; i++) {
      final prev = coords[i - 1];
      final curr = coords[i];
      final midX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    if (showArea) {
      final areaPath = Path.from(linePath)
        ..lineTo(coords.last.dx, plotRect.bottom)
        ..lineTo(coords.first.dx, plotRect.bottom)
        ..close();
      final shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          line.withValues(alpha: 0.24),
          line.withValues(alpha: 0.02),
        ],
      ).createShader(plotRect);
      canvas.drawPath(areaPath, Paint()..shader = shader);
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (showDots) {
      final outerPaint = Paint()..color = line;
      final innerPaint = Paint()..color = surface;
      for (final c in coords) {
        canvas.drawCircle(c, 4.5, outerPaint);
        canvas.drawCircle(c, 2.2, innerPaint);
      }
    }

    for (var i = 0; i < points.length; i++) {
      final label = (xLabels != null && i < xLabels!.length)
          ? xLabels![i]
          : (points[i].label ?? _formatCompactNumber(points[i].x));
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.w500),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (coords[i].dx - tp.width / 2).clamp(plotRect.left, plotRect.right - tp.width);
      tp.paint(canvas, Offset(x, plotRect.bottom + 8));
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dash = 4.0;
    const gap = 4.0;
    var x = start.dx;
    while (x < end.dx) {
      final next = math.min(x + dash, end.dx);
      canvas.drawLine(Offset(x, start.dy), Offset(next, start.dy), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}

@immutable
class DsBarDatum {
  const DsBarDatum({required this.label, required this.value});

  final String label;
  final double value;
}

enum DsBarOrientation { vertical, horizontal }

class DsBarChart extends StatelessWidget {
  const DsBarChart({
    super.key,
    required this.data,
    this.orientation = DsBarOrientation.vertical,
    this.height = 220,
    this.tone = DsTone.primary,
    this.valueSuffix = '',
    this.showValues = true,
  });

  final List<DsBarDatum> data;
  final DsBarOrientation orientation;
  final double height;
  final DsTone tone;
  final String valueSuffix;
  final bool showValues;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _BarChartPainter(
          data: data,
          orientation: orientation,
          bar: paint.tone(tone),
          track: paint.colors.border.withValues(alpha: 0.28),
          grid: paint.colors.border.withValues(alpha: 0.45),
          label: paint.colors.muted,
          valueColor: paint.colors.ink,
          radius: paint.look == DsVisualLook.shadcn ? 4 : 7,
          valueSuffix: valueSuffix,
          showValues: showValues,
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.data,
    required this.orientation,
    required this.bar,
    required this.track,
    required this.grid,
    required this.label,
    required this.valueColor,
    required this.radius,
    required this.valueSuffix,
    required this.showValues,
  });

  final List<DsBarDatum> data;
  final DsBarOrientation orientation;
  final Color bar;
  final Color track;
  final Color grid;
  final Color label;
  final Color valueColor;
  final double radius;
  final String valueSuffix;
  final bool showValues;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final maxValue = data.map((d) => d.value).reduce(math.max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    final barPaint = Paint()..color = bar;
    final trackPaint = Paint()..color = track;

    if (orientation == DsBarOrientation.vertical) {
      const topGutter = 24.0;
      const bottomGutter = 30.0;
      final plotHeight = math.max(1.0, size.height - topGutter - bottomGutter);
      final baselineY = topGutter + plotHeight;

      final gridPaint = Paint()
        ..color = grid
        ..strokeWidth = 1;
      for (var i = 0; i <= 3; i++) {
        final y = topGutter + plotHeight * (i / 3);
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }

      final slot = size.width / data.length;
      final barWidth = math.min(48.0, slot * 0.56);

      for (var i = 0; i < data.length; i++) {
        final item = data[i];
        final barHeight = ((item.value / safeMax) * plotHeight).clamp(4.0, plotHeight);
        final left = i * slot + (slot - barWidth) / 2;
        final rect = Rect.fromLTWH(left, baselineY - barHeight, barWidth, barHeight);

        canvas.drawRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: Radius.circular(radius),
            topRight: Radius.circular(radius),
          ),
          barPaint,
        );

        if (showValues) {
          final valText = '${_formatCompactNumber(item.value)}$valueSuffix';
          final vtp = TextPainter(
            text: TextSpan(
              text: valText,
              style: TextStyle(color: valueColor, fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: slot);
          vtp.paint(canvas, Offset(left + (barWidth - vtp.width) / 2, rect.top - vtp.height - 6));
        }

        final ltp = TextPainter(
          text: TextSpan(
            text: item.label,
            style: TextStyle(color: label, fontSize: 12, fontWeight: FontWeight.w500),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: slot - 4);
        ltp.paint(canvas, Offset(i * slot + (slot - ltp.width) / 2, baselineY + 10));
      }
      return;
    }

    // Horizontal orientation
    const labelWidth = 80.0;
    const valueWidth = 48.0;
    const gap = 12.0;
    final trackLeft = labelWidth + gap;
    final trackWidth = math.max(1.0, size.width - trackLeft - valueWidth - gap);
    final slot = size.height / data.length;
    final barHeight = math.min(20.0, slot * 0.48);

    for (var i = 0; i < data.length; i++) {
      final item = data[i];
      final centerY = i * slot + slot / 2;
      final fillWidth = ((item.value / safeMax) * trackWidth).clamp(4.0, trackWidth);

      final ltp = TextPainter(
        text: TextSpan(
          text: item.label,
          style: TextStyle(color: label, fontSize: 12.5, fontWeight: FontWeight.w500),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: labelWidth);
      ltp.paint(canvas, Offset(0, centerY - ltp.height / 2));

      final trackRect = Rect.fromLTWH(trackLeft, centerY - barHeight / 2, trackWidth, barHeight);
      canvas.drawRRect(
        RRect.fromRectAndRadius(trackRect, Radius.circular(radius)),
        trackPaint,
      );

      final fillRect = Rect.fromLTWH(trackLeft, centerY - barHeight / 2, fillWidth, barHeight);
      canvas.drawRRect(
        RRect.fromRectAndRadius(fillRect, Radius.circular(radius)),
        barPaint,
      );

      if (showValues) {
        final valText = '${_formatCompactNumber(item.value)}$valueSuffix';
        final vtp = TextPainter(
          text: TextSpan(
            text: valText,
            style: TextStyle(color: valueColor, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: valueWidth);
        vtp.paint(canvas, Offset(size.width - vtp.width, centerY - vtp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => true;
}

@immutable
class DsDonutSlice {
  const DsDonutSlice({required this.label, required this.value, required this.tone});

  final String label;
  final double value;
  final DsTone tone;
}

class DsDonutChart extends StatelessWidget {
  const DsDonutChart({
    super.key,
    required this.slices,
    this.size = 176,
    this.strokeWidth = 22,
    this.centerLabel,
    this.centerSubtitle,
  });

  final List<DsDonutSlice> slices;
  final double size;
  final double strokeWidth;
  final String? centerLabel;
  final String? centerSubtitle;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final total = slices.fold<double>(0, (sum, s) => sum + math.max(0, s.value));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _DonutPainter(
                  slices: slices,
                  colors: [for (final s in slices) paint.tone(s.tone)],
                  trackColor: paint.colors.border.withValues(alpha: 0.25),
                  strokeWidth: strokeWidth,
                ),
              ),
              if (centerLabel != null || centerSubtitle != null)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (centerLabel != null)
                      Text(
                        centerLabel!,
                        style: TextStyle(
                          color: paint.colors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    if (centerSubtitle != null)
                      Text(
                        centerSubtitle!,
                        style: TextStyle(
                          color: paint.colors.muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        SizedBox(height: paint.brand.spacing.md),
        Wrap(
          spacing: paint.brand.spacing.md,
          runSpacing: paint.brand.spacing.xs,
          alignment: WrapAlignment.center,
          children: [
            for (final slice in slices)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: paint.tone(slice.tone),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    slice.label,
                    style: TextStyle(color: paint.colors.ink, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  if (total > 0) ...[
                    const SizedBox(width: 4),
                    Text(
                      '(${((slice.value / total) * 100).round()}%)',
                      style: TextStyle(color: paint.colors.muted, fontSize: 12),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.slices,
    required this.colors,
    required this.trackColor,
    required this.strokeWidth,
  });

  final List<DsDonutSlice> slices;
  final List<Color> colors;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = rect.deflate(strokeWidth / 2);
    canvas.drawArc(
      inset,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final total = slices.fold<double>(0, (sum, s) => sum + math.max(0, s.value));
    if (total <= 0) return;

    final gap = slices.length > 1 ? 0.035 : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < slices.length; i++) {
      final rawSweep = (math.max(0, slices[i].value) / total) * math.pi * 2;
      final sweep = math.max(0.0, rawSweep - gap);
      canvas.drawArc(
        inset,
        start + gap / 2,
        sweep,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt,
      );
      start += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}

class DsCarousel extends StatefulWidget {
  const DsCarousel({
    super.key,
    required this.children,
    this.height = 240,
    this.showControls = true,
    this.showCounter = true,
    this.previousSlideTooltip,
    this.nextSlideTooltip,
  });

  final List<Widget> children;
  final double height;
  final bool showControls;
  final bool showCounter;

  /// Tooltip of the previous-slide button. Defaults to `Previous slide`.
  final String? previousSlideTooltip;

  /// Tooltip of the next-slide button. Defaults to `Next slide`.
  final String? nextSlideTooltip;

  @override
  State<DsCarousel> createState() => _DsCarouselState();
}

class _DsCarouselState extends State<DsCarousel> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (widget.children.isEmpty) return;
    final next = index.clamp(0, widget.children.length - 1);
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final count = widget.children.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: paint.colors.surface,
            borderRadius: paint.shape,
            border: Border.all(color: paint.colors.border, width: paint.borderWidth),
          ),
          child: ClipRRect(
            borderRadius: paint.shape,
            child: Stack(
              children: [
                PageView(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _index = index),
                  children: widget.children,
                ),
                if (widget.showControls && count > 1) ...[
                  Positioned(
                    left: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: paint.controlShape,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: paint.colors.isDark ? 0.35 : 0.10),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: DsIconButton(
                          icon: Icons.chevron_left,
                          tooltip: widget.previousSlideTooltip ?? 'Previous slide',
                          variant: DsIconButtonVariant.outline,
                          size: 36,
                          iconSize: 20,
                          onPressed: _index == 0 ? null : () => _go(_index - 1),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: paint.controlShape,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: paint.colors.isDark ? 0.35 : 0.10),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: DsIconButton(
                          icon: Icons.chevron_right,
                          tooltip: widget.nextSlideTooltip ?? 'Next slide',
                          variant: DsIconButtonVariant.outline,
                          size: 36,
                          iconSize: 20,
                          onPressed: _index >= count - 1 ? null : () => _go(_index + 1),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (count > 1) ...[
          SizedBox(height: paint.brand.spacing.sm + 4),
          Row(
            children: [
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < count; i++)
                    GestureDetector(
                      onTap: () => _go(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        width: i == _index ? 22 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == _index ? paint.colors.primary : paint.colors.border,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: widget.showCounter
                    ? Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${_index + 1} / $count',
                          style: TextStyle(
                            color: paint.colors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
