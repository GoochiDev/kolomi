import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/motion.dart';
import '../widgets/parts.dart';

/// Three short pages on how Kolomi works, then the user's name.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  final _name = TextEditingController();
  int _page = 0;

  static const _count = 4;

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _count - 1) {
      KolomiStore.of(context).finishOnboarding(_name.text);
      return;
    }
    _pages.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _count - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const KolomiMark(size: 26),
                  const Spacer(),
                  if (!last)
                    TextButton(
                      onPressed: () => _pages.animateToPage(_count - 1, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic),
                      child: Text('Skip', style: K.sans(14, weight: FontWeight.w500, color: K.muted)),
                    ),
                ],
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    const _Intro(
                      kicker: 'ROUND-UPS',
                      title: 'Spare change,\nput to work.',
                      body: 'Pay \$4.60 for coffee and Kolomi moves the 40¢ to the next dollar into a goal. You never notice it leave.',
                      art: _RoundUpArt(),
                    ),
                    const _Intro(
                      kicker: 'LOCKED GOALS',
                      title: 'Lock it until\nthe date.',
                      body: 'Pick a goal, set a date, and the money stays put until then. There is no early unlock button.',
                      art: _LockArt(),
                    ),
                    const _Intro(
                      kicker: 'PROGRESS',
                      title: 'Watch small\namounts add up.',
                      body: 'Most people save \$20 to \$40 a month this way, without changing a single habit.',
                      art: _GrowthArt(),
                    ),
                    _NamePage(controller: _name, onDone: _next),
                  ],
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _page ? 22 : 8,
                      height: 4,
                      decoration: BoxDecoration(color: i == _page ? K.brand : K.line, borderRadius: BorderRadius.circular(4)),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton(onPressed: _next, child: Text(last ? 'Open Kolomi' : 'Continue')),
              const SizedBox(height: 10),
              Center(child: Text('A demo with made-up data. No real money moves.', style: K.sans(12, color: K.faint))),
            ],
          ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.kicker, required this.title, required this.body, required this.art});
  final String kicker;
  final String title;
  final String body;
  final Widget art;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Spacer(),
      Reveal(child: art),
      const Spacer(),
      Text(kicker, style: K.label(color: K.brand)),
      const SizedBox(height: 10),
      Text(title, style: K.serif(36, height: 1.05)),
      const SizedBox(height: 14),
      Text(body, style: K.sans(15.5, color: K.ink2, height: 1.45)),
      const SizedBox(height: 28),
    ],
  );
}

/// A card payment turning into a round-up.
class _RoundUpArt extends StatelessWidget {
  const _RoundUpArt();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: PaymentRow(
          Purchase(
            id: 'x',
            merchant: 'Brewlane Café',
            category: Category.coffee,
            amountCents: 460,
            roundUpCents: 40,
            goalId: null,
            date: DateTime(2026, 1, 1, 8, 12),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: K.brandDeep, borderRadius: BorderRadius.circular(K.r)),
        child: Row(
          children: [
            const Icon(Icons.south_east_rounded, color: K.brandGlow, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text('\$4.60 → \$5.00', style: K.sans(15, weight: FontWeight.w500, color: Colors.white))),
            Text('+${money(40)} to New laptop', style: K.sans(13.5, weight: FontWeight.w600, color: K.brandGlow)),
          ],
        ),
      ),
    ],
  );
}

class _LockArt extends StatelessWidget {
  const _LockArt();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: K.amberTint,
      borderRadius: BorderRadius.circular(K.r),
      border: Border.all(color: K.amber.withValues(alpha: 0.25)),
    ),
    child: Row(
      children: [
        const Jar(progress: 0.68, size: 92, locked: true),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.lock_rounded, size: 15, color: K.amber),
                  const SizedBox(width: 6),
                  Text('LOCKED', style: K.label(color: K.amber)),
                ],
              ),
              const SizedBox(height: 8),
              Text('Lisbon in spring', style: K.serif(20)),
              const SizedBox(height: 4),
              Text('\$612.40 until Apr 2', style: K.sans(14, color: K.ink2)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GrowthArt extends StatelessWidget {
  const _GrowthArt();

  static const _values = [0, 40, 95, 120, 180, 260, 290, 360, 410, 470, 560, 610, 690, 780];

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SAVED IN 2 WEEKS', style: K.label()),
        const SizedBox(height: 6),
        CountUpMoney(780, style: K.serif(32)),
        const SizedBox(height: 10),
        const SavingsLine(values: _values, color: K.brand, height: 72),
      ],
    ),
  );
}

class _NamePage extends StatelessWidget {
  const _NamePage({required this.controller, required this.onDone});
  final TextEditingController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 56),
        Text('ONE LAST THING', style: K.label(color: K.brand)),
        const SizedBox(height: 10),
        Text('What should we\ncall you?', style: K.serif(36, height: 1.05)),
        const SizedBox(height: 14),
        Text('Only used for your greeting. It stays on this device.', style: K.sans(15.5, color: K.ink2, height: 1.45)),
        const SizedBox(height: 24),
        TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onDone(),
          style: K.sans(17, weight: FontWeight.w500),
          decoration: const InputDecoration(labelText: 'First name', hintText: 'Ada'),
        ),
      ],
    ),
  );
}
