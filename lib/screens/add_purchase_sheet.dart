import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import '../widgets/parts.dart';

/// Opens the "Log a payment" sheet. In a real app this would come from the card feed.
Future<void> showAddPurchase(BuildContext context) {
  return showModalBottomSheet(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _AddPurchaseSheet());
}

class _AddPurchaseSheet extends StatefulWidget {
  const _AddPurchaseSheet();

  @override
  State<_AddPurchaseSheet> createState() => _AddPurchaseSheetState();
}

class _AddPurchaseSheetState extends State<_AddPurchaseSheet> {
  Preset _preset = presets.first;
  late final _amount = TextEditingController(text: (presets.first.amountCents / 100).toStringAsFixed(2));
  late final _merchant = TextEditingController(text: presets.first.merchant);

  // Filled in once the payment is logged, to show the success state.
  Purchase? _done;
  int _before = 0;

  @override
  void dispose() {
    _amount.dispose();
    _merchant.dispose();
    super.dispose();
  }

  void _pick(Preset p) {
    HapticFeedback.selectionClick();
    setState(() {
      _preset = p;
      _amount.text = (p.amountCents / 100).toStringAsFixed(2);
      _merchant.text = p.merchant;
    });
  }

  void _pay(int cents) {
    final store = KolomiStore.of(context);
    HapticFeedback.mediumImpact();
    _before = store.activeGoal?.savedCents ?? store.looseChangeCents;
    final merchant = _merchant.text.trim().isEmpty ? 'Card payment' : _merchant.text.trim();
    final category = merchant == _preset.merchant ? _preset.category : Category.other;
    setState(() => _done = store.addPurchase(merchant: merchant, category: category, amountCents: cents));
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + inset),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(a), child: child),
        ),
        child: _done == null ? _form(context) : _Success(purchase: _done!, before: _before),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final store = KolomiStore.of(context);
    final cents = parseAmount(_amount.text);
    final up = cents == null ? 0 : roundUp(cents, store.multiplier);
    final goal = store.activeGoal;
    return Column(
      key: const ValueKey('form'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Log a payment', style: K.serif(26)),
        const SizedBox(height: 4),
        Text('Kolomi rounds it up to the next dollar.', style: K.sans(14, color: K.muted)),
        const SizedBox(height: 18),
        Text('RECENT PLACES', style: K.label()),
        const SizedBox(height: 10),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: presets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final p = presets[i];
              final on = p == _preset;
              return Pressable(
                onTap: () => _pick(p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
                  decoration: BoxDecoration(
                    color: on ? K.brandTint : K.surface,
                    borderRadius: BorderRadius.circular(K.rs + 2),
                    border: Border.all(color: on ? K.brand : K.line, width: on ? 1.4 : 1),
                  ),
                  child: Row(
                    children: [
                      MerchantMark(p.category, size: 34),
                      const SizedBox(width: 10),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.merchant, style: K.sans(13, weight: FontWeight.w600)),
                          Text(money(p.amountCents), style: K.sans(12, color: K.muted)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: _merchant,
                style: K.sans(16, weight: FontWeight.w500),
                decoration: const InputDecoration(labelText: 'Where'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: K.sans(16, weight: FontWeight.w600),
                decoration: const InputDecoration(labelText: 'Amount', prefixText: '\$ '),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AnimatedOpacity(
          opacity: cents == null ? 0.4 : 1,
          duration: const Duration(milliseconds: 160),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: K.brandDeep, borderRadius: BorderRadius.circular(K.rs + 2)),
            child: Row(
              children: [
                Text(cents == null ? '—' : money(cents), style: K.sans(15, weight: FontWeight.w500, color: Colors.white70)),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white54)),
                Text(cents == null ? '—' : money(nextDollar(cents)), style: K.sans(15, weight: FontWeight.w600, color: Colors.white)),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(up == 0 ? 'No change' : '+${money(up)}', style: K.serif(20, color: K.brandGlow)),
                    Text(
                      goal == null ? 'to loose change' : 'to ${goal.name}${store.multiplier > 1 ? ' · ${store.multiplier}x' : ''}',
                      style: K.sans(11.5, color: Colors.white60),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: cents == null ? null : () => _pay(cents),
          child: Text(cents == null ? 'Enter an amount' : 'Pay ${money(cents)}'),
        ),
      ],
    );
  }
}

/// The moment after paying: a coin drops into the jar and the goal ticks up.
class _Success extends StatelessWidget {
  const _Success({required this.purchase, required this.before});
  final Purchase purchase;
  final int before;

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    final goal = purchase.goalId == null ? null : store.goalById(purchase.goalId!);
    final target = goal?.targetCents ?? 1;
    return Column(
      key: const ValueKey('done'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Center(child: _CoinDrop(from: goal == null ? 0 : before / target, to: goal?.progress ?? 0)),
        const SizedBox(height: 18),
        Center(child: Text('SAVED', style: K.label(color: K.brand))),
        const SizedBox(height: 4),
        Center(child: CountUpMoney(purchase.roundUpCents, style: K.serif(44, color: K.brandDeep), duration: const Duration(milliseconds: 900))),
        const SizedBox(height: 6),
        Center(
          child: Text(
            '${purchase.merchant} ${money(purchase.amountCents)}, rounded to ${money(nextDollar(purchase.amountCents))}',
            style: K.sans(13.5, color: K.muted),
          ),
        ),
        const SizedBox(height: 20),
        if (goal != null)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(goal.iconData, size: 18, color: K.brand),
                    const SizedBox(width: 8),
                    Expanded(child: Text(goal.name, style: K.sans(14.5, weight: FontWeight.w600))),
                    CountUpMoney(goal.savedCents, from: before, style: K.sans(14.5, weight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 12),
                Meter(value: goal.progress),
                const SizedBox(height: 8),
                Text('${percentOf(goal.savedCents, goal.targetCents)}% of ${money(goal.targetCents, showCents: false)}', style: K.sans(12.5, color: K.muted)),
              ],
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ],
    );
  }
}

class _CoinDrop extends StatelessWidget {
  const _CoinDrop({required this.from, required this.to});
  final double from;
  final double to;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 120,
    height: 140,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, t, _) {
        final fall = Curves.easeInQuad.transform((t / 0.45).clamp(0, 1));
        final fill = Curves.easeOutCubic.transform(((t - 0.45) / 0.55).clamp(0, 1));
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(bottom: 0, child: _StaticJar(progress: from + (to - from) * fill)),
            if (t < 0.5)
              Positioned(
                top: -10 + 70 * fall,
                child: Opacity(
                  opacity: t < 0.45 ? 1 : 0,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9A441),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFB07F22), width: 2),
                    ),
                  ),
                ),
              ),
            if (t >= 0.45)
              Positioned(
                top: 6,
                child: Opacity(
                  opacity: (1 - (t - 0.45) / 0.55).clamp(0, 1),
                  child: Transform.translate(
                    offset: Offset(0, -16 * fill),
                    child: Text('+', style: K.serif(22, color: K.brand)),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// The jar without its own fill animation, so the coin drop can drive it.
class _StaticJar extends StatelessWidget {
  const _StaticJar({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) => Jar(progress: progress, size: 110, animate: false);
}
