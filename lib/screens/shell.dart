import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'activity.dart';
import 'add_purchase_sheet.dart';
import 'goals.dart';
import 'home.dart';
import 'settings.dart';

/// The four main tabs, with a soft cross-fade between them, and "Log payment" on Home and Activity.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void goTo(int tab) => setState(() => _tab = tab);

  Widget _page() => switch (_tab) {
    0 => HomeScreen(onSeeAll: () => goTo(1), onSeeGoals: () => goTo(2)),
    1 => const ActivityScreen(),
    2 => const GoalsScreen(),
    _ => const SettingsScreen(),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: KeyedSubtree(key: ValueKey(_tab), child: _page()),
      ),
      floatingActionButton: _tab > 1
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showAddPurchase(context),
              backgroundColor: K.brand,
              foregroundColor: Colors.white,
              elevation: 1,
              highlightElevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              icon: const Icon(Icons.add_rounded, size: 22),
              label: Text('Log payment', style: K.sans(15, weight: FontWeight.w600, color: Colors.white)),
            ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: K.line))),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: goTo,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Activity'),
            NavigationDestination(icon: Icon(Icons.track_changes_outlined), selectedIcon: Icon(Icons.track_changes_rounded), label: 'Goals'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
