import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/jar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Text('Settings', style: K.display(30)),
          const SizedBox(height: 18),
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Round-up boost', style: K.display(20)),
                const SizedBox(height: 4),
                const Text(
                  'Save faster by multiplying every round-up. A 40¢ round-up becomes 80¢ at 2x.',
                  style: TextStyle(color: K.muted),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 1, label: Text('1x')),
                      ButtonSegment(value: 2, label: Text('2x')),
                      ButtonSegment(value: 3, label: Text('3x')),
                    ],
                    selected: {store.multiplier},
                    onSelectionChanged: (s) => store.setMultiplier(s.first),
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: K.sun,
                      selectedForegroundColor: K.ink,
                      side: const BorderSide(color: K.ink, width: 2),
                      textStyle: GoogleFonts.nunito(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your name', style: K.display(20)),
                const SizedBox(height: 10),
                TextFormField(
                  key: ValueKey(store.userName),
                  initialValue: store.userName,
                  textCapitalization: TextCapitalization.words,
                  onFieldSubmitted: store.finishOnboarding,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.person_rounded)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              store.resetDemo();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo data is back to the start')));
            },
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Reset demo data'),
          ),
          const SizedBox(height: 28),
          const Center(child: KolomiLogo(size: 26)),
          const SizedBox(height: 10),
          const Text(
            'Kolomi is a fictional brand made for a portfolio project.\nDemo only: no real money, cards or banks.',
            textAlign: TextAlign.center,
            style: TextStyle(color: K.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}
