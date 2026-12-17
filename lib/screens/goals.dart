import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import '../widgets/parts.dart';
import 'goal_detail.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    final active = store.activeGoal;
    final others = store.goals.where((g) => g.id != store.activeGoalId).toList();
    final locked = store.goals.where((g) => g.isLocked).fold(0, (s, g) => s + g.savedCents);
    var i = 0;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Text('Goals', style: K.serif(30)),
          const SizedBox(height: 4),
          Text('${store.goals.length} goals · ${money(store.totalSavedCents)} saved', style: K.sans(13.5, color: K.muted)),
          const SizedBox(height: 16),
          Reveal(
            index: i++,
            child: Row(
              children: [
                Expanded(child: _Strip(label: 'AVAILABLE', value: money(store.totalSavedCents - locked, showCents: false), icon: Icons.lock_open_rounded)),
                const SizedBox(width: 10),
                Expanded(
                  child: _Strip(label: 'LOCKED', value: money(locked, showCents: false), icon: Icons.lock_rounded, color: K.amber, tint: K.amberTint),
                ),
              ],
            ),
          ),
          if (active != null) ...[
            const SizedBox(height: 20),
            Reveal(index: i++, child: _ActiveGoal(goal: active)),
          ],
          if (others.isNotEmpty) ...[
            const SizedBox(height: 22),
            Reveal(index: i++, child: const SectionTitle('Other goals')),
            for (final g in others)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Reveal(index: i++, child: g.isLocked ? _LockedGoal(goal: g) : _GoalRow(goal: g)),
              ),
          ],
          const SizedBox(height: 4),
          Reveal(index: i++, child: const _NewGoalTile()),
        ],
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.label, required this.value, required this.icon, this.color = K.brand, this.tint = K.brandTint});
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(K.rs + 4)),
    child: Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: K.label(color: color)),
            const SizedBox(height: 3),
            Text(value, style: K.serif(20, color: K.ink)),
          ],
        ),
      ],
    ),
  );
}

class _ActiveGoal extends StatelessWidget {
  const _ActiveGoal({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => openGoal(context, goal.id),
    child: Panel(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 7, height: 7, decoration: const BoxDecoration(color: K.brand, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('ROUND-UPS GO HERE', style: K.label(color: K.brand)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(goal.iconData, size: 20, color: K.ink2),
                    const SizedBox(width: 8),
                    Flexible(child: Text(goal.name, style: K.serif(22))),
                  ],
                ),
                const SizedBox(height: 12),
                CountUpMoney(goal.savedCents, style: K.serif(30, color: K.brandDeep)),
                Text('of ${money(goal.targetCents, showCents: false)} · ${percentOf(goal.savedCents, goal.targetCents)}%', style: K.sans(13, color: K.muted)),
                const SizedBox(height: 14),
                Meter(value: goal.progress),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Jar(progress: goal.progress, size: 112),
        ],
      ),
    ),
  );
}

class _LockedGoal extends StatelessWidget {
  const _LockedGoal({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => openGoal(context, goal.id),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: K.amberTint,
        borderRadius: BorderRadius.circular(K.r),
        border: Border.all(color: K.amber.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: K.surface.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(12)),
                child: Icon(goal.iconData, size: 20, color: K.amber),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name, style: K.sans(15.5, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.lock_rounded, size: 13, color: K.amber),
                        const SizedBox(width: 4),
                        Text('Unlocks ${DateFormat('MMM d').format(goal.lockedUntil!)} · ${goal.daysLeftLocked} days', style: K.sans(12.5, color: K.amber, weight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              ),
              Text(money(goal.savedCents), style: K.serif(19)),
            ],
          ),
          const SizedBox(height: 14),
          Meter(value: goal.progress, color: K.amber, track: K.amber.withValues(alpha: 0.15)),
        ],
      ),
    ),
  );
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => openGoal(context, goal.id),
    child: Panel(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: K.paper, borderRadius: BorderRadius.circular(12)),
                child: Icon(goal.iconData, size: 20, color: K.ink2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name, style: K.sans(15.5, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text('${percentOf(goal.savedCents, goal.targetCents)}% of ${money(goal.targetCents, showCents: false)}', style: K.sans(12.5, color: K.muted)),
                  ],
                ),
              ),
              Text(money(goal.savedCents), style: K.serif(19)),
            ],
          ),
          const SizedBox(height: 14),
          Meter(value: goal.progress, color: K.ink2, track: K.line),
        ],
      ),
    ),
  );
}

class _NewGoalTile extends StatelessWidget {
  const _NewGoalTile();

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => showNewGoal(context),
    child: CustomPaint(
      painter: _Dashed(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_rounded, color: K.brand, size: 20),
            const SizedBox(width: 6),
            Text('New goal', style: K.sans(15, weight: FontWeight.w600, color: K.brand)),
          ],
        ),
      ),
    ),
  );
}

class _Dashed extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(K.r)));
    final paint = Paint()
      ..color = K.brand.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => false;
}

Future<void> showNewGoal(BuildContext context) =>
    showModalBottomSheet(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _NewGoalSheet());

class _NewGoalSheet extends StatefulWidget {
  const _NewGoalSheet();

  @override
  State<_NewGoalSheet> createState() => _NewGoalSheetState();
}

class _NewGoalSheetState extends State<_NewGoalSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  String _icon = goalIcons.keys.first;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cents = parseAmount(_target.text);
    final ok = _name.text.trim().isNotEmpty && cents != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New goal', style: K.serif(26)),
          const SizedBox(height: 4),
          Text('Name it, set a number, and round-ups can start filling it.', style: K.sans(14, color: K.muted)),
          const SizedBox(height: 18),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            style: K.sans(16, weight: FontWeight.w500),
            decoration: const InputDecoration(labelText: 'What for', hintText: 'Concert tickets'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: K.sans(16, weight: FontWeight.w600),
            decoration: const InputDecoration(labelText: 'Target', prefixText: '\$ ', hintText: '300'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text('ICON', style: K.label()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in goalIcons.entries)
                Pressable(
                  onTap: () => setState(() => _icon = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _icon == e.key ? K.brand : K.surface,
                      borderRadius: BorderRadius.circular(K.rs),
                      border: Border.all(color: _icon == e.key ? K.brand : K.line),
                    ),
                    child: Icon(e.value, size: 21, color: _icon == e.key ? Colors.white : K.ink2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: !ok
                ? null
                : () {
                    final store = KolomiStore.of(context);
                    final g = store.createGoal(name: _name.text.trim(), icon: _icon, targetCents: cents);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${g.name} is ready')));
                  },
            child: const Text('Create goal'),
          ),
        ],
      ),
    );
  }
}
