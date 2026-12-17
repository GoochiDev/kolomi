import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// A savings line that draws itself in from the left.
class SavingsLine extends StatelessWidget {
  const SavingsLine({super.key, required this.values, required this.color, this.fill, this.height = 64});
  final List<int> values;
  final Color color;
  final Color? fill;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeInOutCubic,
      builder: (context, t, _) => CustomPaint(painter: _LinePainter(values, color, fill ?? color.withValues(alpha: 0.14), t)),
    ),
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.color, this.fill, this.t);
  final List<int> values;
  final Color color;
  final Color fill;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce(math.min).toDouble();
    final hi = values.reduce(math.max).toDouble();
    final span = (hi - lo).abs() < 1 ? 1.0 : hi - lo;
    Offset at(int i) => Offset(size.width * i / (values.length - 1), size.height - 6 - (values[i] - lo) / span * (size.height - 14));

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      final a = at(i - 1), b = at(i);
      final mid = (a.dx + b.dx) / 2;
      line.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * t + 4, size.height));
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(area, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), [fill, fill.withValues(alpha: 0)]));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
    if (t > 0.98) {
      final end = at(values.length - 1);
      canvas.drawCircle(end, 6.5, Paint()..color = color.withValues(alpha: 0.25));
      canvas.drawCircle(end, 3.2, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.t != t || old.values != values;
}

/// Thin vertical bars that grow in, the newest one highlighted.
class WeekBars extends StatelessWidget {
  const WeekBars({super.key, required this.values, required this.labels, required this.color, required this.dim, required this.labelColor, this.height = 96});
  final List<int> values;
  final List<String> labels;
  final Color color;
  final Color dim;
  final Color labelColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final top = math.max(1, values.fold(0, math.max));
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: values[i] / top),
                    duration: Duration(milliseconds: 600 + 90 * i),
                    curve: Curves.easeOutCubic,
                    builder: (context, f, _) => Container(
                      height: math.max(3, (height - 24) * f),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(color: i == values.length - 1 ? color : dim, borderRadius: BorderRadius.circular(5)),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(labels[i], style: TextStyle(fontSize: 10.5, color: labelColor, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
