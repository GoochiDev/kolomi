import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/bits.dart';
import '../widgets/jar.dart';

void openGoal(BuildContext context, String id) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => GoalDetailScreen(goalId: id)));
}

class GoalDetailScreen extends StatefulWidget {
  const GoalDetailScreen({super.key, required this.goalId});
  final String goalId;

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> with SingleTickerProviderStateMixin {
  // Padlock "snap" with a tiny shake, like shot 5 of the explainer.
  late final AnimationController _snap = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void dispose() {
    _snap.dispose();
    super.dispose();
  }

  Future<void> _chooseLock() async {
    final options = [('2 weeks', 14), ('1 month', 30), ('3 months', 90), ('6 months', 182)];
    final days = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lock this jar for…', style: K.display(26)),
            const SizedBox(height: 6),
            const Text(
              'Locked money can\'t be moved out until the date. There\'s no early unlock, that\'s the point.',
              style: TextStyle(color: K.muted),
            ),
            const SizedBox(height: 16),
            for (final (label, d) in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: KCard(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  onTap: () => Navigator.pop(context, d),
                  child: Row(
                    children: [
                      Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                      const Spacer(),
                      Text(
                        'until ${DateFormat('MMM d').format(DateTime.now().add(Duration(days: d)))}',
                        style: const TextStyle(color: K.muted),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (days == null || !mounted) return;
    KolomiStore.of(context).lockGoal(widget.goalId, Duration(days: days));
    _snap.forward(from: 0);
  }

  Future<void> _moveToSpending() async {
    final store = KolomiStore.of(context);
    final goal = store.goalById(widget.goalId)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: K.cream,
        title: Text('Move ${money(goal.savedCents)} to spending?', style: K.display(22)),
        content: const Text('Your jar goes back to empty. In this demo no real money moves.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep saving')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Move it', style: TextStyle(color: K.coral)),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final moved = store.moveToSpending(goal.id);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${money(moved)} moved to spending')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    final goal = store.goalById(widget.goalId);
    if (goal == null) return const Scaffold();
    final active = store.activeGoalId == goal.id;
    final fromRoundUps = store.purchases.where((p) => p.goalId == goal.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name),
        actions: [
          if (!goal.isLocked)
            PopupMenuButton<String>(
              color: K.paper,
              onSelected: (_) {
                store.deleteGoal(goal.id);
                Navigator.pop(context);
              },
              itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Delete jar'))],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          KCard(
            color: goal.isReached ? K.leaf.withValues(alpha: 0.25) : K.sun,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Jar(fill: goal.progress, size: 160),
                    Positioned(
                      right: -14,
                      bottom: 6,
                      child: AnimatedBuilder(
                        animation: _snap,
                        builder: (context, child) {
                          final t = _snap.value;
                          final scale = goal.isLocked ? (t == 0 ? 1.0 : Curves.elasticOut.transform(t).clamp(0.0, 1.4)) : 0.0;
                          final shake = t > 0.2 && t < 0.4 ? math.sin(t * 90) * 4 : 0.0;
                          return Transform.translate(
                            offset: Offset(shake, 0),
                            child: Transform.scale(scale: scale, child: child),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: K.coral,
                            shape: BoxShape.circle,
                            border: Border.all(color: K.ink, width: 3),
                          ),
                          child: const Icon(Icons.lock_rounded, color: Colors.white, size: 30),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(money(goal.savedCents), style: K.display(40)),
                Text(
                  'of ${money(goal.targetCents, showCents: false)} · ${(goal.progress * 100).round()}%',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                KProgress(value: goal.progress, height: 18),
                const SizedBox(height: 10),
                Text(
                  goal.isReached ? 'Goal reached! 🎉 Time to treat yourself.' : '${money(goal.targetCents - goal.savedCents)} to go',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (goal.isLocked)
            KCard(
              color: K.coral.withValues(alpha: 0.2),
              child: Row(
                children: [
                  const Icon(Icons.lock_clock_rounded, size: 32),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Locked until ${DateFormat('MMM d, y').format(goal.lockedUntil!)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        Text('${goal.daysLeftLocked} days left. Round-ups can still go in.', style: const TextStyle(color: K.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (goal.isLocked) const SizedBox(height: 16),
          if (!active)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FilledButton.icon(
                onPressed: () => store.setActiveGoal(goal.id),
                icon: const Icon(Icons.bolt_rounded),
                label: const Text('Send my round-ups here'),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Center(child: Pill('This jar gets your round-ups', icon: Icons.bolt_rounded)),
            ),
          if (!goal.isLocked) ...[
            OutlinedButton.icon(onPressed: _chooseLock, icon: const Icon(Icons.lock_outline_rounded), label: const Text('Lock this jar')),
            const SizedBox(height: 12),
            if (goal.savedCents > 0)
              TextButton(
                onPressed: _moveToSpending,
                child: const Text(
                  'Move savings to spending',
                  style: TextStyle(color: K.muted, fontWeight: FontWeight.w800),
                ),
              ),
          ],
          const SizedBox(height: 16),
          if (fromRoundUps.isNotEmpty)
            KCard(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Round-ups in this jar', style: K.display(20)),
                  for (final p in fromRoundUps.take(6)) PurchaseTile(p),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
