import 'dart:math' as math;

import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'atoms.dart';
import 'look.dart';

@immutable
class DsLinePoint {
  const DsLinePoint(this.x, this.y);

  final double x;
  final double y;
}

class DsLineChart extends StatelessWidget {
  const DsLineChart({
    super.key,
    required this.points,
    this.height = 180,
    this.tone = DsTone.primary,
  });

  final List<DsLinePoint> points;
  final double height;
  final DsTone tone;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _LineChartPainter(
          points: points,
          line: paint.tone(tone),
          grid: paint.colors.border,
          stroke: paint.colors.isHighContrast ? 3 : 2,
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.line,
    required this.grid,
    required this.stroke,
  });

  final List<DsLinePoint> points;
  final Color line;
  final Color grid;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (points.length < 2) return;
    final minX = points.map((p) => p.x).reduce(math.min);
    final maxX = points.map((p) => p.x).reduce(math.max);
    final minY = points.map((p) => p.y).reduce(math.min);
    final maxY = points.map((p) => p.y).reduce(math.max);
    final dx = (maxX - minX).abs() < 0.0001 ? 1.0 : maxX - minX;
    final dy = (maxY - minY).abs() < 0.0001 ? 1.0 : maxY - minY;
    Offset map(DsLinePoint p) {
      final x = ((p.x - minX) / dx) * size.width;
      final y = size.height - ((p.y - minY) / dy) * size.height;
      return Offset(x, y);
    }

    final path = Path()..moveTo(map(points.first).dx, map(points.first).dy);
    for (final point in points.skip(1)) {
      final offset = map(point);
      path.lineTo(offset.dx, offset.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round,
    );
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
    this.height = 180,
    this.tone = DsTone.primary,
  });

  final List<DsBarDatum> data;
  final DsBarOrientation orientation;
  final double height;
  final DsTone tone;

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
          label: paint.colors.muted,
          radius: paint.look == DsVisualLook.shadcn ? 3 : 6,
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
    required this.label,
    required this.radius,
  });

  final List<DsBarDatum> data;
  final DsBarOrientation orientation;
  final Color bar;
  final Color label;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final maxValue = data.map((d) => d.value).reduce(math.max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    final fill = Paint()..color = bar;
    if (orientation == DsBarOrientation.vertical) {
      final slot = size.width / data.length;
      final barWidth = slot * 0.56;
      for (var i = 0; i < data.length; i++) {
        final h = (data[i].value / safeMax) * (size.height - 18);
        final left = slot * i + (slot - barWidth) / 2;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, size.height - 18 - h, barWidth, h),
          Radius.circular(radius),
        );
        canvas.drawRRect(rect, fill);
        _label(canvas, data[i].label, Offset(slot * i + slot / 2, size.height - 14), size.width / data.length);
      }
    } else {
      final slot = size.height / data.length;
      final barHeight = slot * 0.56;
      for (var i = 0; i < data.length; i++) {
        final w = (data[i].value / safeMax) * (size.width - 72);
        final top = slot * i + (slot - barHeight) / 2;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(68, top, w, barHeight),
          Radius.circular(radius),
        );
        canvas.drawRRect(rect, fill);
        _label(canvas, data[i].label, Offset(32, top + barHeight / 2), 60);
      }
    }
  }

  void _label(Canvas canvas, String text, Offset center, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: label, fontSize: 11)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, Offset(center.dx - painter.width / 2, center.dy - painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => true;
}

@immutable
class DsDonutSlice {
  const DsDonutSlice({required this.label, required this.value, required this.color});

  final String label;
  final double value;
  final Color color;
}

class DsDonutChart extends StatelessWidget {
  const DsDonutChart({
    super.key,
    required this.slices,
    this.size = 180,
    this.centerLabel,
  });

  final List<DsDonutSlice> slices;
  final double size;
  final String? centerLabel;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(
          slices: slices,
          track: paint.colors.border,
          stroke: paint.colors.isHighContrast ? 22 : 18,
        ),
        child: centerLabel == null
            ? null
            : Center(
                child: Text(
                  centerLabel!,
                  style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700),
                ),
              ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.slices, required this.track, required this.stroke});

  final List<DsDonutSlice> slices;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = rect.deflate(stroke);
    final total = slices.fold<double>(0, (sum, slice) => sum + slice.value);
    canvas.drawArc(
      inset,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final slice in slices) {
      final sweep = (slice.value / total) * math.pi * 2;
      canvas.drawArc(
        inset,
        start,
        sweep,
        false,
        Paint()
          ..color = slice.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.butt,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}

class DsCarousel extends StatefulWidget {
  const DsCarousel({
    super.key,
    required this.children,
    this.height = 180,
  });

  final List<Widget> children;
  final double height;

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
    _controller.animateToPage(next, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: Row(
            children: [
              DsIconButton(
                icon: Icons.chevron_left,
                tooltip: 'Previous slide',
                variant: DsIconButtonVariant.outline,
                onPressed: _index == 0 ? null : () => _go(_index - 1),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _index = index),
                  children: widget.children,
                ),
              ),
              DsIconButton(
                icon: Icons.chevron_right,
                tooltip: 'Next slide',
                variant: DsIconButtonVariant.outline,
                onPressed: _index >= widget.children.length - 1 ? null : () => _go(_index + 1),
              ),
            ],
          ),
        ),
        SizedBox(height: paint.brand.spacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              Container(
                width: i == _index ? 16 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _index ? paint.colors.primary : paint.colors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
