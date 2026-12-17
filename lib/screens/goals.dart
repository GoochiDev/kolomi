import 'package:material_ui/material_ui.dart';

import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/bits.dart';
import 'goal_detail.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Row(
            children: [
              Expanded(child: Text('Your jars', style: K.display(30))),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 18)),
                onPressed: () => showCreateGoal(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('New goal'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${money(store.totalSavedCents)} saved across ${store.goals.length} ${store.goals.length == 1 ? 'jar' : 'jars'}',
            style: const TextStyle(color: K.muted, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          for (final g in store.goals) ...[
            GoalCard(goal: g, active: g.id == store.activeGoalId, onTap: () => openGoal(context, g.id)),
            const SizedBox(height: 16),
          ],
          if (store.goals.isEmpty)
            KCard(
              color: K.sun,
              child: Column(
                children: [
                  Text('No jars yet', style: K.display(22)),
                  const SizedBox(height: 6),
                  const Text('Make a goal and your round-ups start filling it.', textAlign: TextAlign.center),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showCreateGoal(BuildContext context) {
  return showModalBottomSheet(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _CreateGoalSheet());
}

class _CreateGoalSheet extends StatefulWidget {
  const _CreateGoalSheet();

  @override
  State<_CreateGoalSheet> createState() => _CreateGoalSheetState();
}

class _CreateGoalSheetState extends State<_CreateGoalSheet> {
  static const _emojis = ['💻', '🏖️', '🎧', '✈️', '🚲', '🎁', '🏠', '🎓', '📷', '🐶'];
  static const _ideas = [('New phone', '📱', '900'), ('Concert tickets', '🎤', '250'), ('Rainy day fund', '☂️', '1000')];

  final _name = TextEditingController();
  final _target = TextEditingController();
  String _emoji = _emojis.first;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = parseAmount(_target.text);
    final ready = _name.text.trim().isNotEmpty && target != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('New goal', style: K.display(26)),
            const SizedBox(height: 4),
            const Text('What are you saving for?', style: TextStyle(color: K.muted)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (name, emoji, amount) in _ideas)
                  ActionChip(
                    label: Text('$emoji $name'),
                    backgroundColor: K.paper,
                    side: const BorderSide(color: K.ink, width: 1.5),
                    shape: const StadiumBorder(),
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700, color: K.ink),
                    onPressed: () => setState(() {
                      _name.text = name;
                      _target.text = amount;
                      _emoji = emoji;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final e in {_emoji, ..._emojis})
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _emoji = e),
                        child: EmojiBadge(e, color: e == _emoji ? K.sun : K.paper, size: 50),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Goal name', hintText: 'New laptop'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _target,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Target', prefixText: '\$ ', hintText: '1200'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: !ready
                  ? null
                  : () {
                      final store = KolomiStore.of(context);
                      final goal = store.createGoal(name: _name.text.trim(), emoji: _emoji, targetCents: target);
                      Navigator.pop(context);
                      openGoal(context, goal.id);
                    },
              child: const Text('Create jar'),
            ),
          ],
        ),
      ),
    );
  }
}
