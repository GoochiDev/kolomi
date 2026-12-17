import 'package:material_ui/material_ui.dart';

import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/bits.dart';
import '../widgets/jar.dart';
import 'goal_detail.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSeeAll, required this.onSeeGoals});
  final VoidCallback onSeeAll;
  final VoidCallback onSeeGoals;

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    final goal = store.activeGoal;
    final recent = store.purchases.take(3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hi, ${store.userName} 👋', style: K.display(28)),
                    const SizedBox(height: 2),
                    const Text(
                      'Small change, big wins.',
                      style: TextStyle(color: K.muted, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 24,
                backgroundColor: K.coral,
                child: Text(store.userName.characters.first.toUpperCase(), style: K.display(22, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // The big jar card.
          KCard(
            color: K.sun,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
            onTap: goal == null ? onSeeGoals : () => openGoal(context, goal.id),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal == null ? 'No goal yet' : '${goal.emoji}  ${goal.name}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      const SizedBox(height: 10),
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: (goal?.savedCents ?? store.looseChangeCents).toDouble()),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(money(v.round()), style: K.display(38)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        goal == null ? 'Create a goal to start filling a jar.' : 'of ${money(goal.targetCents, showCents: false)} goal',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      if (goal != null) KProgress(value: goal.progress, height: 14),
                      if (goal != null && goal.isLocked) ...[
                        const SizedBox(height: 10),
                        Pill('Locked · ${goal.daysLeftLocked} days', icon: Icons.lock_rounded, color: K.paper),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Jar(fill: goal?.progress ?? 0.05, size: 112),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Rounded up\nthis week',
                  value: '+${money(store.weekRoundUpCents)}',
                  color: K.leaf.withValues(alpha: 0.22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Stat(label: 'Round-up\nboost', value: '${store.multiplier}x', color: K.coral.withValues(alpha: 0.25)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Stat(label: 'Saved in\nall jars', value: money(store.totalSavedCents, showCents: false), color: K.paper),
              ),
            ],
          ),
          const SizedBox(height: 16),

          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Last 7 days', style: K.display(20)),
                const SizedBox(height: 4),
                const Text('Spare change dropped in your jar each day', style: TextStyle(color: K.muted)),
                const SizedBox(height: 14),
                WeeklyChart(days: store.lastSevenDays),
              ],
            ),
          ),
          const SizedBox(height: 16),

          KCard(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Text('Recent round-ups', style: K.display(20)),
                    const Spacer(),
                    TextButton(
                      onPressed: onSeeAll,
                      child: const Text(
                        'See all',
                        style: TextStyle(color: K.leafDark, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                for (final p in recent) PurchaseTile(p),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return KCard(
      color: color,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: K.display(22)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: K.muted, height: 1.2),
          ),
        ],
      ),
    );
  }
}
