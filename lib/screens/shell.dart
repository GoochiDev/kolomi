import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'activity.dart';
import 'add_purchase_sheet.dart';
import 'goals.dart';
import 'home.dart';
import 'settings.dart';

/// The four main tabs, plus the "Add purchase" button on Jar and Activity.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void goTo(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(onSeeAll: () => goTo(1), onSeeGoals: () => goTo(2)),
          const ActivityScreen(),
          const GoalsScreen(),
          const SettingsScreen(),
        ],
      ),
      floatingActionButton: _tab > 1
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showAddPurchase(context),
              backgroundColor: K.leaf,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(side: BorderSide(color: K.ink, width: 2.5)),
              icon: const Icon(Icons.add_rounded, size: 28),
              label: const Text('Add purchase', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: K.paper,
          border: Border(top: BorderSide(color: K.ink, width: 2)),
        ),
        child: NavigationBar(
          backgroundColor: K.paper,
          indicatorColor: K.sun,
          selectedIndex: _tab,
          onDestinationSelected: goTo,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings_rounded), label: 'Jar'),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Activity',
            ),
            NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag_rounded), label: 'Goals'),
            NavigationDestination(icon: Icon(Icons.tune_outlined), selectedIcon: Icon(Icons.tune_rounded), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
