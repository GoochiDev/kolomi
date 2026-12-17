import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../money.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/parts.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _rename(BuildContext context, KolomiStore store) async {
    final c = TextEditingController(text: store.userName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(controller: c, autofocus: true, textCapitalization: TextCapitalization.words),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Save')),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) store.finishOnboarding(name);
  }

  Future<void> _reset(BuildContext context, KolomiStore store) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset the demo?'),
        content: Text('Goals and payments go back to the sample month.', style: K.sans(14.5, color: K.ink2)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Reset', style: K.sans(14, weight: FontWeight.w600, color: K.red)),
          ),
        ],
      ),
    );
    if (ok == true) store.resetDemo();
  }

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    final goal = store.activeGoal;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Text('Settings', style: K.serif(30)),
          const SizedBox(height: 18),
          Panel(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: K.brandTint,
                  child: Text(store.userName.characters.first.toUpperCase(), style: K.serif(20, color: K.brand)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(store.userName, style: K.sans(16, weight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('Demo account · US dollars', style: K.sans(13, color: K.muted)),
                    ],
                  ),
                ),
                TextButton(onPressed: () => _rename(context, store), child: const Text('Edit')),
              ],
            ),
          ),
          const _Heading('ROUND-UPS'),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Boost', style: K.sans(15, weight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text('Multiply every round-up.', style: K.sans(13, color: K.muted)),
                        ],
                      ),
                    ),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: K.brand,
                        selectedForegroundColor: Colors.white,
                        foregroundColor: K.ink2,
                        side: const BorderSide(color: K.line),
                        textStyle: K.sans(13.5, weight: FontWeight.w600),
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const [
                        ButtonSegment(value: 1, label: Text('1x')),
                        ButtonSegment(value: 2, label: Text('2x')),
                        ButtonSegment(value: 3, label: Text('3x')),
                      ],
                      selected: {store.multiplier},
                      onSelectionChanged: (s) {
                        HapticFeedback.selectionClick();
                        store.setMultiplier(s.first);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    key: ValueKey(store.multiplier),
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: K.paper, borderRadius: BorderRadius.circular(K.rs)),
                    child: Text.rich(
                      TextSpan(
                        style: K.sans(13.5, color: K.ink2),
                        children: [
                          const TextSpan(text: 'A \$4.60 coffee saves '),
                          TextSpan(text: money(roundUp(460, store.multiplier)), style: K.sans(13.5, weight: FontWeight.w600, color: K.brand)),
                          const TextSpan(text: '.'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _Row(icon: Icons.call_split_rounded, title: 'Round-ups go to', value: goal?.name ?? 'Loose change'),
                const Divider(indent: 52),
                const _Row(icon: Icons.credit_card_outlined, title: 'Linked card', value: 'Demo card ·· 4821'),
              ],
            ),
          ),
          const _Heading('APP'),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _Row(icon: Icons.restart_alt_rounded, title: 'Reset demo data', onTap: () => _reset(context, store)),
                const Divider(indent: 52),
                _Row(
                  icon: Icons.description_outlined,
                  title: 'Open-source licences',
                  onTap: () => showLicensePage(context: context, applicationName: 'Kolomi'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Center(child: KolomiMark(size: 22, color: K.faint, wordColor: K.faint)),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Kolomi is a made-up brand for a portfolio demo.\nNo real money moves.',
              textAlign: TextAlign.center,
              style: K.sans(12.5, color: K.faint, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(4, 24, 4, 8), child: Text(text, style: K.label()));
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, this.value, this.onTap});
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(K.r),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: [
          Icon(icon, size: 21, color: K.ink2),
          const SizedBox(width: 15),
          Expanded(child: Text(title, style: K.sans(15, weight: FontWeight.w500))),
          if (value != null) Text(value!, style: K.sans(14, color: K.muted)),
          if (onTap != null) const Icon(Icons.chevron_right_rounded, color: K.faint),
        ],
      ),
    ),
  );
}
