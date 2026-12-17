import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../theme.dart';

/// A chunky rounded progress bar that animates when it changes.
class KProgress extends StatelessWidget {
  const KProgress({super.key, required this.value, this.height = 16, this.color = K.leaf});
  final double value;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: K.cream,
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: K.ink, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
        builder: (context, v, _) => Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: Container(color: color),
          ),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = K.sun, this.icon});
  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: K.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: K.ink), const SizedBox(width: 4)],
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: K.ink),
          ),
        ],
      ),
    );
  }
}

/// The emoji badge in a tinted circle.
class EmojiBadge extends StatelessWidget {
  const EmojiBadge(this.emoji, {super.key, this.color = K.sun, this.size = 48});
  final String emoji;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: K.ink, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: size * 0.48)),
    );
  }
}

/// One purchase row: what was bought, and the spare change it saved.
class PurchaseTile extends StatelessWidget {
  const PurchaseTile(this.p, {super.key, this.goalName});
  final Purchase p;
  final String? goalName;

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(p.date).format(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          EmojiBadge(p.category.emoji, color: p.category.tint, size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.merchant, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text(
                  goalName == null ? time : '$time · to $goalName',
                  style: const TextStyle(color: K.muted, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('-${money(p.amountCents)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 4),
              if (p.roundUpCents > 0) Pill('+${money(p.roundUpCents)}', color: K.leaf.withValues(alpha: 0.25)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Goal card used on the Goals list.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.goal, required this.active, this.onTap});
  final Goal goal;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return KCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EmojiBadge(goal.emoji, color: goal.isReached ? K.leaf.withValues(alpha: 0.35) : K.sun),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name, style: K.display(20)),
                    const SizedBox(height: 2),
                    Text(
                      '${money(goal.savedCents)} of ${money(goal.targetCents, showCents: false)}',
                      style: const TextStyle(color: K.muted, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              if (goal.isLocked) const Icon(Icons.lock_rounded, color: K.ink),
            ],
          ),
          const SizedBox(height: 14),
          KProgress(value: goal.progress),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (active) const Pill('Getting round-ups', color: K.sun, icon: Icons.bolt_rounded),
              if (goal.isLocked) Pill('Locked · ${goal.daysLeftLocked} days left', color: K.coral.withValues(alpha: 0.35)),
              if (goal.isReached) Pill('Goal reached', color: K.leaf.withValues(alpha: 0.35), icon: Icons.celebration_rounded),
              Pill('${(goal.progress * 100).round()}%', color: K.paper),
            ],
          ),
        ],
      ),
    );
  }
}

/// Seven small bars for the last seven days of round-ups.
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.days});
  final List<(String, int)> days;

  @override
  Widget build(BuildContext context) {
    final maxValue = days.fold(1, (m, d) => d.$2 > m ? d.$2 : m);
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      days[i].$2 == 0 ? '' : money(days[i].$2),
                      style: const TextStyle(fontSize: 10, color: K.muted, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: days[i].$2 / maxValue),
                      duration: Duration(milliseconds: 500 + i * 80),
                      curve: Curves.easeOutBack,
                      builder: (context, v, _) => Container(
                        height: 8 + 62 * v.clamp(0.0, 1.2),
                        decoration: BoxDecoration(
                          color: i == days.length - 1 ? K.leaf : K.sun,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: K.ink, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      days[i].$1,
                      style: const TextStyle(fontWeight: FontWeight.w800, color: K.muted),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
