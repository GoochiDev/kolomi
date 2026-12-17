import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../theme.dart';

/// A merchant's category icon on a quiet tinted square.
class MerchantMark extends StatelessWidget {
  const MerchantMark(this.category, {super.key, this.size = 40});
  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = category.tones;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.3)),
      child: Icon(category.icon, size: size * 0.5, color: fg),
    );
  }
}

/// A slim progress bar that fills when it first appears.
class Meter extends StatelessWidget {
  const Meter({super.key, required this.value, this.color = K.brand, this.track = K.brandTint, this.height = 6});
  final double value;
  final Color color;
  final Color track;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: track),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0, 1)),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: v,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// One card payment as a list row: merchant, when, amount, and the spare change it saved.
class PaymentRow extends StatelessWidget {
  const PaymentRow(this.p, {super.key, this.showDay = false});
  final Purchase p;
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final when = showDay ? DateFormat('EEE, h:mm a').format(p.date) : DateFormat('h:mm a').format(p.date);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          MerchantMark(p.category),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.merchant, style: K.sans(15, weight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${p.category.label} · $when', style: K.sans(12.5, color: K.muted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('−${money(p.amountCents)}', style: K.sans(15, weight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(
                p.roundUpCents == 0 ? 'no change' : '+${money(p.roundUpCents)} saved',
                style: K.sans(12.5, weight: FontWeight.w500, color: p.roundUpCents == 0 ? K.faint : K.brand),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Recent payments ......... See all" row above a block.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10, top: 4),
    child: Row(
      children: [
        Text(title, style: K.serif(19)),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(action!, style: K.sans(13.5, weight: FontWeight.w600, color: K.brand)),
          ),
      ],
    ),
  );
}

/// The Kolomi mark: a small jar with a coin slot, plus the wordmark.
class KolomiMark extends StatelessWidget {
  const KolomiMark({super.key, this.size = 28, this.color = K.brand, this.showWord = true, this.wordColor = K.ink, this.cutout = Colors.white});
  final double size;
  final Color color;
  final Color cutout;
  final Color wordColor;
  final bool showWord;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(size: Size.square(size), painter: _MarkPainter(color, cutout)),
      if (showWord) ...[
        SizedBox(width: size * 0.32),
        Text('kolomi', style: K.serif(size * 0.82, weight: FontWeight.w600, color: wordColor)),
      ],
    ],
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color, this.cutout);
  final Color color;
  final Color cutout;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final body = RRect.fromLTRBR(w * 0.1, w * 0.26, w * 0.9, w * 0.98, Radius.circular(w * 0.24));
    canvas.drawRRect(body, Paint()..color = color);
    canvas.drawRRect(RRect.fromLTRBR(w * 0.24, w * 0.04, w * 0.76, w * 0.2, Radius.circular(w * 0.05)), Paint()..color = color);
    // the coin slot and a coin dropping in
    canvas.drawRRect(RRect.fromLTRBR(w * 0.36, w * 0.42, w * 0.64, w * 0.5, Radius.circular(w * 0.04)), Paint()..color = cutout);
    canvas.drawCircle(Offset(w * 0.5, w * 0.72), w * 0.12, Paint()..color = cutout.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color || old.cutout != cutout;
}

/// A measured glass jar that fills to [progress]. Used on goal screens.
class Jar extends StatelessWidget {
  const Jar({super.key, required this.progress, this.size = 120, this.locked = false, this.animate = true});
  final double progress;
  final double size;
  final bool locked;
  final bool animate;

  @override
  Widget build(BuildContext context) => !animate
      ? CustomPaint(size: Size(size * 0.8, size), painter: _JarPainter(progress.clamp(0, 1), locked))
      : TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: progress.clamp(0, 1)),
    duration: const Duration(milliseconds: 1500),
    curve: Curves.easeOutCubic,
    builder: (context, p, _) => CustomPaint(size: Size(size * 0.8, size), painter: _JarPainter(p, locked)),
  );
}

class _JarPainter extends CustomPainter {
  _JarPainter(this.p, this.locked);
  final double p;
  final bool locked;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final body = RRect.fromLTRBR(w * 0.04, h * 0.17, w * 0.96, h * 0.99, Radius.circular(w * 0.2));
    final ink = Paint()
      ..color = K.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    // glass
    canvas.drawRRect(body, Paint()..color = K.surface);
    // liquid with a gentle wave on top
    canvas.save();
    canvas.clipRRect(body);
    final top = body.bottom - (body.height - 4) * p;
    final fill = locked ? K.amber : K.brand;
    final wave = Path()..moveTo(body.left, top);
    for (var x = 0.0; x <= w; x += 2) {
      wave.lineTo(body.left + x, top + math.sin(x / w * math.pi * 2) * 2.2);
    }
    wave
      ..lineTo(body.right, body.bottom)
      ..lineTo(body.left, body.bottom)
      ..close();
    canvas.drawPath(wave, Paint()..color = fill.withValues(alpha: 0.9));
    canvas.restore();
    // measure ticks
    final tick = Paint()
      ..color = K.ink.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    for (var i = 1; i < 4; i++) {
      final y = body.bottom - body.height * i / 4;
      canvas.drawLine(Offset(body.left + 6, y), Offset(body.left + (i == 2 ? 18 : 12), y), tick);
    }
    canvas.drawRRect(body, ink);
    // neck and lid
    canvas.drawRRect(RRect.fromLTRBR(w * 0.2, h * 0.08, w * 0.8, h * 0.17, const Radius.circular(3)), Paint()..color = locked ? K.amber : K.ink);
    canvas.drawRRect(RRect.fromLTRBR(w * 0.38, h * 0.115, w * 0.62, h * 0.135, const Radius.circular(2)), Paint()..color = K.paper);
  }

  @override
  bool shouldRepaint(_JarPainter old) => old.p != p || old.locked != locked;
}
