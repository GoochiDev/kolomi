import 'models.dart';
import 'money.dart';

/// A believable first week of spending, so the demo never opens empty.
class DemoData {
  DemoData(this.goals, this.purchases);
  final List<Goal> goals;
  final List<Purchase> purchases;

  factory DemoData.create() {
    final now = DateTime.now();
    DateTime at(int daysAgo, int hour, int minute) {
      final d = DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
      return d.isAfter(now) ? now.subtract(const Duration(minutes: 45)) : d;
    }

    final laptop = Goal(
      id: 'goal-laptop',
      name: 'New laptop',
      emoji: '💻',
      targetCents: 120000,
      createdAt: now.subtract(const Duration(days: 40)),
    );
    final trip = Goal(
      id: 'goal-trip',
      name: 'Beach weekend',
      emoji: '🏖️',
      targetCents: 45000,
      savedCents: 31250,
      lockedUntil: now.add(const Duration(days: 21)),
      createdAt: now.subtract(const Duration(days: 70)),
    );

    const spends = [
      ('Brewlane Café', Category.coffee, 460, 0, 8, 12),
      ('Hopcab ride', Category.ride, 1850, 0, 9, 3),
      ('Leaf & Co. Market', Category.food, 2735, 1, 18, 40),
      ('Brewlane Café', Category.coffee, 525, 1, 8, 5),
      ('Reelbox', Category.streaming, 1299, 2, 21, 15),
      ('Slice House', Category.food, 1420, 3, 20, 22),
      ('Hopcab ride', Category.ride, 1275, 3, 23, 8),
      ('Brewlane Café', Category.coffee, 460, 4, 8, 30),
      ('Thread Lab', Category.shopping, 3990, 5, 15, 45),
      ('Brewlane Café', Category.coffee, 610, 6, 9, 10),
      ('Hopcab ride', Category.ride, 2210, 6, 18, 55),
    ];

    var i = 0;
    final purchases = [
      for (final (merchant, category, cents, daysAgo, hour, minute) in spends)
        Purchase(
          id: 'demo-${i++}',
          merchant: merchant,
          category: category,
          amountCents: cents,
          roundUpCents: roundUp(cents, 1),
          goalId: laptop.id,
          date: at(daysAgo, hour, minute),
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    // Older savings plus this week's round-ups.
    laptop.savedCents = 78400 + purchases.fold(0, (s, p) => s + p.roundUpCents);

    return DemoData([laptop, trip], purchases);
  }
}
