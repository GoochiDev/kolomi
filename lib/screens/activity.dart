import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models.dart';
import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/bits.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('EEEE, MMM d').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);

    // Group purchases by day, newest first.
    final groups = <String, List<Purchase>>{};
    for (final p in store.purchases) {
      groups.putIfAbsent(_dayLabel(p.date), () => []).add(p);
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          Text('Activity', style: K.display(30)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: KCard(
                  color: K.paper,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Spent this week',
                        style: TextStyle(color: K.muted, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(money(store.weekSpentCents), style: K.display(24)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: KCard(
                  color: K.leaf,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Saved from it',
                        style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text('+${money(store.weekRoundUpCents)}', style: K.display(24, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final entry in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 4),
              child: Text(
                entry.key,
                style: const TextStyle(fontWeight: FontWeight.w800, color: K.muted),
              ),
            ),
            KCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  for (final (i, p) in entry.value.indexed) ...[
                    if (i > 0) const Divider(height: 1, color: K.line),
                    PurchaseTile(p, goalName: p.goalId == null ? null : store.goalById(p.goalId!)?.name),
                  ],
                ],
              ),
            ),
          ],
          if (store.purchases.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: Center(
                child: Text('No purchases yet. Tap "Add purchase" to try one.', style: TextStyle(color: K.muted)),
              ),
            ),
        ],
      ),
    );
  }
}
