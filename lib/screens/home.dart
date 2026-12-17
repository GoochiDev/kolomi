import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/motion.dart';
import '../widgets/parts.dart';
import 'goal_detail.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSeeAll, required this.onSeeGoals});
  final VoidCallback onSeeAll;
  final VoidCallback onSeeGoals;

  String _greeting() {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 18 ? 'Good afternoon' : 'Good evening');
  }

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    final goal = store.activeGoal;
    final today = store.purchases.where((p) => DateUtils.isSameDay(p.date, DateTime.now())).length;
    final recent = store.purchases.take(4).toList();
    final top = store.topCategory;
    var i = 0;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          Reveal(
            index: i++,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_greeting(), style: K.sans(13.5, color: K.muted)),
                      const SizedBox(height: 2),
                      Text(store.userName, style: K.serif(26)),
                    ],
                  ),
                ),
                const _IconButton(Icons.notifications_none_rounded),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 19,
                  backgroundColor: K.brandTint,
                  child: Text(store.userName.characters.first.toUpperCase(), style: K.sans(15, weight: FontWeight.w600, color: K.brand)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Reveal(index: i++, child: _BalanceCard(store: store)),
          const SizedBox(height: 12),
          Reveal(
            index: i++,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'TODAY',
                      cents: store.todayRoundUpCents,
                      note: today == 1 ? 'from 1 payment' : 'from $today payments',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: 'LAST 30 DAYS',
                      cents: store.monthRoundUpCents,
                      note: '${store.last30.where((p) => p.roundUpCents > 0).length} round-ups',
                      tinted: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (goal != null) ...[
            const SizedBox(height: 24),
            Reveal(index: i++, child: SectionTitle('Saving for', action: 'All goals', onAction: onSeeGoals)),
            Reveal(index: i++, child: _GoalCard(goal: goal, store: store)),
          ],
          if (top != null) ...[
            const SizedBox(height: 12),
            Reveal(index: i++, child: _InsightCard(category: top.$1, cents: top.$2)),
          ],
          const SizedBox(height: 24),
          Reveal(index: i++, child: SectionTitle('Recent payments', action: 'See all', onAction: onSeeAll)),
          Reveal(
            index: i++,
            child: Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: recent.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(child: Text('No payments yet. Log one to see a round-up.', style: K.sans(14, color: K.muted))),
                    )
                  : Column(
                      children: [
                        for (var j = 0; j < recent.length; j++) ...[
                          if (j > 0) const Divider(indent: 52),
                          PaymentRow(recent[j], showDay: !DateUtils.isSameDay(recent[j].date, DateTime.now())),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.line), color: K.surface),
    child: Icon(icon, size: 20, color: K.ink2),
  );
}

/// The dark green hero: total saved, this week's change, and a 30-day line.
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.store});
  final KolomiStore store;

  @override
  Widget build(BuildContext context) {
    final series = store.savingsSeries(30);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      decoration: BoxDecoration(color: K.brandDeep, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('TOTAL SAVED', style: K.label(color: Colors.white.withValues(alpha: 0.6))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_upward_rounded, size: 13, color: K.brandGlow),
                    const SizedBox(width: 3),
                    Text('${money(store.weekRoundUpCents)} this week', style: K.sans(12, weight: FontWeight.w600, color: K.brandGlow)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CountUpMoney(store.totalSavedCents, style: K.serif(44, color: Colors.white, weight: FontWeight.w400)),
          const SizedBox(height: 4),
          Text('across ${store.goals.length} goals', style: K.sans(13, color: Colors.white.withValues(alpha: 0.6))),
          const SizedBox(height: 14),
          SavingsLine(values: series, color: K.brandGlow, fill: K.brandGlow.withValues(alpha: 0.22), height: 66),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('30 days ago', style: K.sans(11, color: Colors.white.withValues(alpha: 0.45))),
              const Spacer(),
              Text('Today', style: K.sans(11, color: Colors.white.withValues(alpha: 0.45))),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.cents, required this.note, this.tinted = false});
  final String label;
  final int cents;
  final String note;
  final bool tinted;

  @override
  Widget build(BuildContext context) => Panel(
    color: tinted ? K.brandTint : K.surface,
    border: !tinted,
    radius: K.rs + 4,
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: K.label(color: tinted ? K.brand : K.muted)),
        const SizedBox(height: 8),
        CountUpMoney(cents, style: K.serif(26, color: tinted ? K.brandDeep : K.ink)),
        const SizedBox(height: 4),
        Text(note, style: K.sans(12.5, color: tinted ? K.brand : K.muted)),
      ],
    ),
  );
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.store});
  final Goal goal;
  final KolomiStore store;

  @override
  Widget build(BuildContext context) {
    final weekly = store.weeklyIntoGoal(goal.id, 4);
    final perWeek = weekly.isEmpty ? 0 : weekly.reduce((a, b) => a + b) ~/ weekly.length;
    final left = goal.targetCents - goal.savedCents;
    final weeks = perWeek == 0 ? null : (left / perWeek).ceil();
    return Pressable(
      onTap: () => openGoal(context, goal.id),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: K.brandTint, borderRadius: BorderRadius.circular(12)),
                  child: Icon(goal.iconData, size: 20, color: K.brand),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.name, style: K.sans(15.5, weight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('${money(goal.savedCents)} of ${money(goal.targetCents, showCents: false)}', style: K.sans(13, color: K.muted)),
                    ],
                  ),
                ),
                Text('${percentOf(goal.savedCents, goal.targetCents)}%', style: K.serif(22, color: K.brand)),
              ],
            ),
            const SizedBox(height: 14),
            Meter(value: goal.progress),
            const SizedBox(height: 10),
            Text(
              goal.isReached
                  ? 'Goal reached. Time to treat yourself.'
                  : weeks == null
                  ? '${money(left)} to go'
                  : store.multiplier < 3 && weeks > 26
                  ? '${money(left)} to go · a 3x boost gets you there in ${_span((weeks * store.multiplier / 3).ceil())}'
                  : '${money(left)} to go · about ${_span(weeks)} at this pace',
              style: K.sans(12.5, color: K.ink2),
            ),
          ],
        ),
      ),
    );
  }
}

String _span(int weeks) => weeks > 8 ? '${(weeks / 4.3).round()} months' : '$weeks weeks';

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.category, required this.cents});
  final Category category;
  final int cents;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        MerchantMark(category, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: K.sans(13.5, color: K.ink2, height: 1.4),
              children: [
                TextSpan(text: '${category.label} ', style: K.sans(13.5, weight: FontWeight.w600, height: 1.4)),
                TextSpan(text: 'gave you the most spare change this month: ${money(cents)}.'),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
