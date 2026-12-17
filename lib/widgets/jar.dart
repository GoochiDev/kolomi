import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The smiling Kolomi savings jar. [fill] runs from 0 (empty) to 1 (full).
/// The fill animates smoothly whenever it changes.
class Jar extends StatelessWidget {
  const Jar({super.key, required this.fill, this.size = 180, this.wave = 0});
  final double fill;
  final double size;
  final double wave; // shifts the liquid's wave, for a gentle wobble

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: fill.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutBack,
      builder: (context, value, _) => CustomPaint(
        size: Size(size, size * 1.2),
        painter: _JarPainter(fill: value.clamp(0.0, 1.0), wave: wave),
      ),
    );
  }
}

class _JarPainter extends CustomPainter {
  _JarPainter({required this.fill, required this.wave});
  final double fill;
  final double wave;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final stroke = Paint()
      ..color = K.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.5, w * 0.03)
      ..strokeJoin = StrokeJoin.round;

    // Body of the jar.
    final body = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.08, h * 0.2, w * 0.92, h * 0.97), Radius.circular(w * 0.2));
    final bodyPath = Path()..addRRect(body);
    canvas.drawRRect(body, Paint()..color = Colors.white.withValues(alpha: 0.85));

    // The savings inside: green with a wavy top, and coins in it.
    canvas.save();
    canvas.clipPath(bodyPath);
    final top = body.bottom - (body.height * 0.92) * fill;
    if (fill > 0.005) {
      final liquid = Path()..moveTo(body.left, body.bottom);
      liquid.lineTo(body.left, top);
      for (double x = body.left; x <= body.right; x += 2) {
        final y = top + math.sin((x / w) * math.pi * 3 + wave) * h * 0.012;
        liquid.lineTo(x, y);
      }
      liquid
        ..lineTo(body.right, body.bottom)
        ..close();
      canvas.drawPath(liquid, Paint()..color = K.leaf);
      canvas.drawRect(
        Rect.fromLTRB(body.left, top + h * 0.02, body.right, top + h * 0.045),
        Paint()..color = Colors.white.withValues(alpha: 0.18),
      );

      // Coins resting in the jar, from the bottom up. Same spots every time.
      final rnd = math.Random(7);
      final r = w * 0.065;
      for (var i = 0; i < 26; i++) {
        final row = i ~/ 5;
        final cx = body.left + w * 0.14 + (i % 5) * w * 0.15 + rnd.nextDouble() * w * 0.04 + (row.isOdd ? w * 0.06 : 0);
        final cy = body.bottom - r * 1.1 - row * r * 1.55;
        // Coins stay under the face and inside the glass.
        if (cy - r < top + h * 0.03 || cy - r < h * 0.6 || cx + r > body.right - w * 0.02) continue;
        final coin = Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: r * 1.5);
        canvas.drawOval(coin, Paint()..color = K.sun);
        canvas.drawOval(
          coin,
          Paint()
            ..color = K.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1.5, w * 0.016),
        );
      }
    }
    canvas.restore();

    // Shine on the glass.
    canvas.drawLine(
      Offset(body.left + w * 0.1, body.top + h * 0.12),
      Offset(body.left + w * 0.1, body.top + h * 0.3),
      Paint()
        ..color = Colors.white
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawRRect(body, stroke);

    // Neck and lid with a coin slot.
    final neck = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.26, h * 0.14, w * 0.74, h * 0.22), Radius.circular(w * 0.03));
    canvas.drawRRect(neck, Paint()..color = K.paper);
    canvas.drawRRect(neck, stroke);
    final lid = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.18, h * 0.03, w * 0.82, h * 0.15), Radius.circular(w * 0.06));
    canvas.drawRRect(lid, Paint()..color = K.coral);
    canvas.drawRRect(lid, stroke);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.5, h * 0.09), width: w * 0.24, height: h * 0.025), Radius.circular(w)),
      Paint()..color = K.ink,
    );

    // The smiling face.
    final faceY = h * 0.5;
    final eye = Paint()..color = K.ink;
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.37, faceY), width: w * 0.07, height: w * 0.1), eye);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.63, faceY), width: w * 0.07, height: w * 0.1), eye);
    final cheek = Paint()..color = K.coral.withValues(alpha: 0.55);
    canvas.drawCircle(Offset(w * 0.27, faceY + h * 0.06), w * 0.045, cheek);
    canvas.drawCircle(Offset(w * 0.73, faceY + h * 0.06), w * 0.045, cheek);
    final smile = Paint()
      ..color = K.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.5, w * 0.03)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, faceY + h * 0.035), width: w * 0.22, height: h * 0.1),
      0.25,
      math.pi - 0.5,
      false,
      smile,
    );
  }

  @override
  bool shouldRepaint(_JarPainter old) => old.fill != fill || old.wave != wave;
}

/// A single gold coin, used for the drop animation.
class Coin extends StatelessWidget {
  const Coin({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: K.sun,
        shape: BoxShape.circle,
        border: Border.all(color: K.ink, width: 2.5),
      ),
      alignment: Alignment.center,
      child: Text('\$', style: K.display(size * 0.5)),
    );
  }
}

/// The jar logo next to the "Kolomi" wordmark.
class KolomiLogo extends StatelessWidget {
  const KolomiLogo({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Jar(fill: 0.55, size: size),
        SizedBox(width: size * 0.25),
        Text('Kolomi', style: K.display(size * 0.95)),
      ],
    );
  }
}
