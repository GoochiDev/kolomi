import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import '../widgets/parts.dart';

/// Every payment, grouped by day, with a filter by category.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  Category? _filter;

  String _dayLabel(DateTime d) {
    final now = DateTime.now();
    if (DateUtils.isSameDay(d, now)) return 'Today';
    if (DateUtils.isSameDay(d, now.subtract(const Duration(days: 1)))) return 'Yesterday';
    return DateFormat('EEEE, MMM d').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    final month = store.last30;
    final spent = month.fold(0, (s, p) => s + p.amountCents);
    final saved = month.fold(0, (s, p) => s + p.roundUpCents);
    final shown = store.purchases.where((p) => _filter == null || p.category == _filter).toList()..sort((a, b) => b.date.compareTo(a.date));

    final days = <DateTime, List<Purchase>>{};
    for (final p in shown) {
      days.putIfAbsent(DateUtils.dateOnly(p.date), () => []).add(p);
    }
    final used = {for (final p in store.purchases) p.category};

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverList.list(
              children: [
                Text('Activity', style: K.serif(30)),
                const SizedBox(height: 4),
                Text('Last 30 days', style: K.sans(13.5, color: K.muted)),
                const SizedBox(height: 16),
                Reveal(
                  child: Panel(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        _Figure('Spent', money(spent, showCents: false)),
                        const _Rule(),
                        _Figure('Rounded up', money(saved), accent: true),
                        const _Rule(),
                        _Figure('Payments', '${month.length}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _Chip('All', selected: _filter == null, onTap: () => setState(() => _filter = null)),
                  for (final c in Category.values.where(used.contains))
                    _Chip(c.label, icon: c.icon, selected: _filter == c, onTap: () => setState(() => _filter = _filter == c ? null : c)),
                ],
              ),
            ),
          ),
          if (days.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.receipt_long_outlined, size: 40, color: K.faint),
                    const SizedBox(height: 12),
                    Text('No payments here yet', style: K.serif(20)),
                    const SizedBox(height: 6),
                    Text('Log a payment and its round-up shows up here.', textAlign: TextAlign.center, style: K.sans(14, color: K.muted)),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              sliver: SliverList.builder(
                itemCount: days.length,
                itemBuilder: (context, i) {
                  final day = days.keys.elementAt(i);
                  final list = days[day]!;
                  final daySaved = list.fold(0, (s, p) => s + p.roundUpCents);
                  return Reveal(
                    index: i.clamp(0, 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                          child: Row(
                            children: [
                              Text(_dayLabel(day), style: K.sans(13, weight: FontWeight.w600, color: K.ink2)),
                              const Spacer(),
                              Text('+${money(daySaved)} saved', style: K.sans(12.5, weight: FontWeight.w500, color: K.brand)),
                            ],
                          ),
                        ),
                        Panel(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          child: Column(
                            children: [
                              for (var j = 0; j < list.length; j++) ...[if (j > 0) const Divider(indent: 52), PaymentRow(list[j])],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, {this.accent = false});
  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: K.serif(21, color: accent ? K.brand : K.ink)),
        const SizedBox(height: 4),
        Text(label, style: K.sans(12, color: K.muted)),
      ],
    ),
  );
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => Container(width: 1, height: 34, color: K.line);
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {required this.selected, required this.onTap, this.icon});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? K.ink : K.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? K.ink : K.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 15, color: selected ? Colors.white : K.ink2), const SizedBox(width: 6)],
            Text(label, style: K.sans(13, weight: FontWeight.w500, color: selected ? Colors.white : K.ink2)),
          ],
        ),
      ),
    ),
  );
}
