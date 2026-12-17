import 'dart:math';

import 'models.dart';
import 'money.dart';

/// Thirty believable days of card payments, so the demo never opens empty
/// and the charts have a real shape. Every merchant is made up.
class DemoData {
  DemoData(this.goals, this.purchases);
  final List<Goal> goals;
  final List<Purchase> purchases;

  factory DemoData.create() {
    final now = DateTime.now();
    final rng = Random(17); // same demo every time

    final laptop = Goal(id: 'goal-laptop', name: 'New laptop', icon: 'laptop', targetCents: 140000, createdAt: now.subtract(const Duration(days: 64)));
    final trip = Goal(
      id: 'goal-trip',
      name: 'Lisbon in spring',
      icon: 'travel',
      targetCents: 90000,
      savedCents: 61240,
      lockedUntil: now.add(const Duration(days: 38)),
      createdAt: now.subtract(const Duration(days: 120)),
    );
    final buffer = Goal(id: 'goal-buffer', name: 'Rainy-day buffer', icon: 'shield', targetCents: 200000, savedCents: 118000, createdAt: now.subtract(const Duration(days: 210)));

    // (merchant, category, typical cents, spread cents, chance per day, hour)
    const habits = [
      ('Brewlane Café', Category.coffee, 480, 90, 0.7, 8),
      ('Northline Transit', Category.transport, 275, 0, 0.55, 9),
      ('Hopcab', Category.transport, 1650, 700, 0.18, 22),
      ('Leaf & Co. Market', Category.groceries, 3150, 1500, 0.22, 18),
      ('Slice House', Category.dining, 1480, 400, 0.12, 20),
      ('Noodle Bar 88', Category.dining, 1260, 300, 0.1, 13),
      ('Pageturn Books', Category.shopping, 1899, 600, 0.04, 16),
      ('Thread Lab', Category.shopping, 4290, 1500, 0.04, 15),
    ];

    final purchases = <Purchase>[];
    var n = 0;
    for (var day = 29; day >= 0; day--) {
      for (final (merchant, category, typical, spread, chance, hour) in habits) {
        if (rng.nextDouble() > chance) continue;
        final cents = typical + (spread == 0 ? 0 : rng.nextInt(spread * 2) - spread);
        final date = DateTime(now.year, now.month, now.day - day, hour, rng.nextInt(55) + 2);
        if (date.isAfter(now)) continue;
        purchases.add(_p(n++, merchant, category, cents, date, laptop.id));
      }
    }
    // Monthly subscriptions.
    for (final (merchant, cents, dayOfMonthAgo) in const [('Reelbox', 1299, 11), ('Tunewave', 1099, 24), ('Cloudnest storage', 299, 4)]) {
      purchases.add(_p(n++, merchant, Category.subscriptions, cents, DateTime(now.year, now.month, now.day - dayOfMonthAgo, 7, 30), laptop.id));
    }
    purchases.sort((a, b) => b.date.compareTo(a.date));

    // Savings from before these thirty days, plus the round-ups in them.
    laptop.savedCents = 52480 + purchases.fold(0, (s, p) => s + p.roundUpCents);

    return DemoData([laptop, trip, buffer], purchases);
  }

  static Purchase _p(int i, String merchant, Category category, int cents, DateTime date, String goalId) => Purchase(
    id: 'demo-$i',
    merchant: merchant,
    category: category,
    amountCents: cents,
    roundUpCents: roundUp(cents, 1),
    goalId: goalId,
    date: date,
  );
}
