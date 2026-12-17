import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/jar.dart';

/// Opens the "Add a purchase" sheet. In a real app this would come from the
/// user's card; in the demo you type it in and watch the round-up happen.
Future<void> showAddPurchase(BuildContext context) {
  return showModalBottomSheet(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _AddPurchaseSheet());
}

class _AddPurchaseSheet extends StatefulWidget {
  const _AddPurchaseSheet();

  @override
  State<_AddPurchaseSheet> createState() => _AddPurchaseSheetState();
}

class _AddPurchaseSheetState extends State<_AddPurchaseSheet> {
  final _merchant = TextEditingController(text: presets.first.merchant);
  final _amount = TextEditingController(text: '4.60');
  Category _category = presets.first.category;
  Purchase? _saved;
  double _fillBefore = 0;

  @override
  void dispose() {
    _merchant.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _pick(Preset p) {
    setState(() {
      _merchant.text = p.merchant;
      _amount.text = (p.amountCents / 100).toStringAsFixed(2);
      _category = p.category;
    });
  }

  void _pay() {
    final cents = parseAmount(_amount.text);
    if (cents == null) return;
    final store = KolomiStore.of(context);
    _fillBefore = store.activeGoal?.progress ?? 0;
    final merchant = _merchant.text.trim().isEmpty ? _category.label : _merchant.text.trim();
    setState(() => _saved = store.addPurchase(merchant: merchant, category: _category, amountCents: cents));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        child: _saved == null ? _form(context) : _RoundUpMoment(purchase: _saved!, fillBefore: _fillBefore),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final store = KolomiStore.of(context);
    final cents = parseAmount(_amount.text);
    final goal = store.activeGoal;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Add a purchase', style: K.display(26)),
          const SizedBox(height: 4),
          const Text('Pick one or type your own. Kolomi rounds it up.', style: TextStyle(color: K.muted)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in presets)
                ChoiceChip(
                  label: Text('${p.category.emoji} ${p.merchant}'),
                  selected: _merchant.text == p.merchant,
                  onSelected: (_) => _pick(p),
                  selectedColor: K.sun,
                  backgroundColor: K.paper,
                  side: const BorderSide(color: K.ink, width: 1.5),
                  shape: const StadiumBorder(),
                  showCheckmark: false,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w700, color: K.ink),
                ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _merchant,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Where', prefixIcon: Icon(Icons.storefront_rounded)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: K.display(24),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '\$ ',
              prefixStyle: K.display(24),
              errorText: _amount.text.isNotEmpty && cents == null ? 'Type an amount like 4.60' : null,
            ),
          ),
          const SizedBox(height: 16),
          if (cents != null)
            KCard(
              color: K.leaf.withValues(alpha: 0.18),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.savings_rounded, color: K.leafDark),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      roundUp(cents, store.multiplier) == 0
                          ? '${money(cents)} is already a whole dollar, so nothing to round up.'
                          : '${money(cents)} rounds up to ${money(nextDollar(cents))}. '
                                '+${money(roundUp(cents, store.multiplier))} goes to ${goal?.name ?? 'your loose change'}'
                                '${store.multiplier > 1 ? ' (${store.multiplier}x boost)' : ''}.',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          FilledButton(onPressed: cents == null ? null : _pay, child: Text(cents == null ? 'Pay' : 'Pay ${money(cents)}')),
        ],
      ),
    );
  }
}

/// The moment from the explainer: the total rolls up, a coin drops, the jar gulps.
class _RoundUpMoment extends StatefulWidget {
  const _RoundUpMoment({required this.purchase, required this.fillBefore});
  final Purchase purchase;
  final double fillBefore;

  @override
  State<_RoundUpMoment> createState() => _RoundUpMomentState();
}

class _RoundUpMomentState extends State<_RoundUpMoment> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();

  late final Animation<double> _roll = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _drop = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.35, 0.68, curve: Curves.easeInQuad),
  );
  late final Animation<double> _gulp = TweenSequence([
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 68),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.14).chain(CurveTween(curve: Curves.easeOut)), weight: 8),
    TweenSequenceItem(tween: Tween(begin: 1.14, end: 0.94), weight: 8),
    TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 16),
  ]).animate(_c);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    final p = widget.purchase;
    final goal = p.goalId == null ? null : store.goalById(p.goalId!);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final shown = p.amountCents + (spareChange(p.amountCents) * _roll.value).round();
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                p.merchant,
                style: const TextStyle(color: K.muted, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(money(p.amountCents), style: K.display(26, color: K.muted)),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Icon(Icons.arrow_forward_rounded)),
                  Text(money(shown), style: K.display(40)),
                ],
              ),
              SizedBox(
                height: 230,
                child: LayoutBuilder(
                  builder: (context, box) {
                    const jarSize = 130.0;
                    final coinY = -20 + (230 - jarSize * 1.2 + 10) * _drop.value;
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.bottomCenter,
                      children: [
                        Transform.scale(
                          scale: _gulp.value,
                          alignment: Alignment.bottomCenter,
                          child: Jar(fill: _c.value > 0.68 ? (goal?.progress ?? 0.3) : widget.fillBefore, size: jarSize),
                        ),
                        if (_c.value > 0.3 && _c.value < 0.7)
                          Positioned(
                            top: coinY,
                            left: box.maxWidth / 2 - 17,
                            child: Transform.rotate(angle: _drop.value * 6, child: const Coin()),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              AnimatedOpacity(
                opacity: _c.value > 0.7 ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: Column(
                  children: [
                    Text(
                      p.roundUpCents == 0 ? 'Whole dollar, nothing to round up' : '+${money(p.roundUpCents)} saved',
                      style: K.display(28, color: K.leafDark),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      goal == null
                          ? 'Kept as loose change until you make a goal.'
                          : 'Into your ${goal.emoji} ${goal.name} jar · ${(goal.progress * 100).round()}% there',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Nice!')),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
