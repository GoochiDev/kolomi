import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/motion.dart';
import '../widgets/parts.dart';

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
  // The padlock snaps shut with a small shake when a goal is locked.
  late final AnimationController _snap = AnimationController(vsync: this, duration: const Duration(milliseconds: 700), value: 1);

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
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lock this goal', style: K.serif(26)),
            const SizedBox(height: 6),
            Text('Locked money can\'t be moved out until the date. There is no early unlock.', style: K.sans(14, color: K.muted, height: 1.4)),
            const SizedBox(height: 16),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < options.length; i++) ...[
                    if (i > 0) const Divider(),
                    InkWell(
                      onTap: () => Navigator.pop(context, options[i].$2),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        child: Row(
                          children: [
                            Text(options[i].$1, style: K.sans(15.5, weight: FontWeight.w600)),
                            const Spacer(),
                            Text(
                              'until ${DateFormat('MMM d').format(DateTime.now().add(Duration(days: options[i].$2)))}',
                              style: K.sans(14, color: K.muted),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_right_rounded, color: K.faint),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (days == null || !mounted) return;
    HapticFeedback.heavyImpact();
    KolomiStore.of(context).lockGoal(widget.goalId, Duration(days: days));
    _snap.forward(from: 0);
  }

  Future<void> _moveToSpending(Goal goal) async {
    final store = KolomiStore.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Move ${money(goal.savedCents)} to spending?'),
        content: Text('This goal goes back to \$0. In this demo no real money moves.', style: K.sans(14.5, color: K.ink2, height: 1.4)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep saving')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Move it', style: K.sans(14, weight: FontWeight.w600, color: K.red)),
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
    final weekly = store.weeklyIntoGoal(goal.id, 6);
    final hasRoundUps = weekly.any((w) => w > 0);
    final monthIn = store.last30.where((p) => p.goalId == goal.id).fold(0, (s, p) => s + p.roundUpCents);
    final tone = goal.isLocked ? K.amber : K.brand;
    final recent = store.purchases.where((p) => p.goalId == goal.id).take(3).toList();
    var i = 0;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!goal.isLocked)
            PopupMenuButton<String>(
              color: K.surface,
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: (_) {
                store.deleteGoal(goal.id);
                Navigator.pop(context);
              },
              itemBuilder: (_) => [PopupMenuItem(value: 'delete', child: Text('Delete goal', style: K.sans(14, color: K.red)))],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Reveal(
            index: i++,
            child: Row(
              children: [
                Icon(goal.iconData, size: 20, color: tone),
                const SizedBox(width: 8),
                Text(
                  goal.isLocked ? 'LOCKED GOAL' : (active ? 'ACTIVE GOAL' : (goal.isReached ? 'GOAL REACHED' : 'GOAL')),
                  style: K.label(color: tone),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Reveal(index: i++, child: Text(goal.name, style: K.serif(32))),
          const SizedBox(height: 18),
          Reveal(
            index: i++,
            child: Panel(
              color: goal.isLocked ? K.amberTint : K.surface,
              border: !goal.isLocked,
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Jar(progress: goal.progress, size: 140, locked: goal.isLocked),
                      if (goal.isLocked)
                        Positioned(
                          right: -8,
                          bottom: 4,
                          child: AnimatedBuilder(
                            animation: _snap,
                            builder: (context, child) {
                              final t = _snap.value;
                              final scale = Curves.elasticOut.transform(t).clamp(0.0, 1.3);
                              final shake = t > 0.2 && t < 0.45 ? math.sin(t * 80) * 3 : 0.0;
                              return Transform.translate(offset: Offset(shake, 0), child: Transform.scale(scale: scale, child: child));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: K.amber,
                                shape: BoxShape.circle,
                                border: Border.all(color: K.amberTint, width: 3),
                              ),
                              child: const Icon(Icons.lock_rounded, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 22),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SAVED', style: K.label()),
                        const SizedBox(height: 6),
                        CountUpMoney(goal.savedCents, style: K.serif(34, color: goal.isLocked ? K.ink : K.brandDeep)),
                        const SizedBox(height: 4),
                        Text('of ${money(goal.targetCents, showCents: false)}', style: K.sans(14, color: K.muted)),
                        const SizedBox(height: 14),
                        Meter(value: goal.progress, color: tone, track: goal.isLocked ? K.amber.withValues(alpha: 0.15) : K.brandTint),
                        const SizedBox(height: 8),
                        Text('${percentOf(goal.savedCents, goal.targetCents)}% there', style: K.sans(13, weight: FontWeight.w600, color: tone)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Reveal(
            index: i++,
            child: Row(
              children: [
                _Fact('To go', money(math.max(0, goal.targetCents - goal.savedCents), showCents: false)),
                const SizedBox(width: 10),
                goal.isLocked ? _Fact('Days locked', '${goal.daysLeftLocked} left') : _Fact('Last 30 days', '+${money(monthIn)}'),
                const SizedBox(width: 10),
                _Fact('Started', DateFormat('MMM d').format(goal.createdAt)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (goal.isLocked)
            Reveal(index: i++, child: _LockTimeline(goal: goal))
          else if (hasRoundUps)
            Reveal(
              index: i++,
              child: Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Weekly round-ups', style: K.sans(15, weight: FontWeight.w600)),
                        const Spacer(),
                        Text('+${money(weekly.last)} this week', style: K.sans(12.5, weight: FontWeight.w600, color: K.brand)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    WeekBars(
                      values: weekly,
                      labels: [
                        for (var w = weekly.length - 1; w >= 1; w--) DateFormat('MMM d').format(DateTime.now().subtract(Duration(days: 7 * w))),
                        'This wk',
                      ],
                      color: K.brand,
                      dim: K.brandTint,
                      labelColor: K.muted,
                      height: 110,
                    ),
                  ],
                ),
              ),
            ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 22),
            Reveal(index: i++, child: const SectionTitle('Latest round-ups')),
            Reveal(
              index: i++,
              child: Panel(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Column(
                  children: [
                    for (var j = 0; j < recent.length; j++) ...[if (j > 0) const Divider(indent: 52), PaymentRow(recent[j], showDay: true)],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          if (!active)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  store.setActiveGoal(goal.id);
                },
                icon: const Icon(Icons.call_split_rounded, size: 20),
                label: const Text('Send round-ups here'),
              ),
            ),
          if (!goal.isLocked) ...[
            OutlinedButton.icon(onPressed: _chooseLock, icon: const Icon(Icons.lock_outline_rounded, size: 19), label: const Text('Lock this goal')),
            if (goal.savedCents > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TextButton(
                  onPressed: () => _moveToSpending(goal),
                  child: Text('Move savings to spending', style: K.sans(14, weight: FontWeight.w500, color: K.muted)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Panel(
      radius: K.rs + 2,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: K.sans(12, color: K.muted)),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: K.serif(19))),
        ],
      ),
    ),
  );
}

/// How far through its lock a goal is, from the day it started to the unlock date.
class _LockTimeline extends StatelessWidget {
  const _LockTimeline({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final start = goal.createdAt;
    final end = goal.lockedUntil!;
    final total = end.difference(start).inHours;
    final done = DateTime.now().difference(start).inHours;
    final fmt = DateFormat('MMM d');
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.event_available_outlined, size: 18, color: K.amber),
              const SizedBox(width: 8),
              Text('Unlocks ${DateFormat('EEEE, MMM d').format(end)}', style: K.sans(15, weight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          Text('${goal.daysLeftLocked} days left. Round-ups can still go in; nothing comes out early.', style: K.sans(13, color: K.muted, height: 1.4)),
          const SizedBox(height: 14),
          Meter(value: total <= 0 ? 1 : done / total, color: K.amber, track: K.amber.withValues(alpha: 0.15), height: 8),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(fmt.format(start), style: K.sans(12, color: K.muted)),
              const Spacer(),
              Text(fmt.format(end), style: K.sans(12, color: K.muted)),
            ],
          ),
        ],
      ),
    );
  }
}
