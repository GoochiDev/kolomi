import 'package:material_ui/material_ui.dart';

enum Category { coffee, transport, subscriptions, groceries, dining, shopping, other }

extension CategoryLook on Category {
  String get label => const {
    Category.coffee: 'Coffee',
    Category.transport: 'Transport',
    Category.subscriptions: 'Subscriptions',
    Category.groceries: 'Groceries',
    Category.dining: 'Dining',
    Category.shopping: 'Shopping',
    Category.other: 'Other',
  }[this]!;

  IconData get icon => const {
    Category.coffee: Icons.local_cafe_outlined,
    Category.transport: Icons.directions_car_outlined,
    Category.subscriptions: Icons.autorenew_rounded,
    Category.groceries: Icons.shopping_basket_outlined,
    Category.dining: Icons.restaurant_outlined,
    Category.shopping: Icons.shopping_bag_outlined,
    Category.other: Icons.receipt_long_outlined,
  }[this]!;

  /// (background, foreground). Quiet, low-saturation tints so the brand green stays the loudest thing.
  (Color, Color) get tones => switch (this) {
    Category.coffee => (const Color(0xFFF1E9DD), const Color(0xFF7A5A2E)),
    Category.transport => (const Color(0xFFE5EBF0), const Color(0xFF3C5A73)),
    Category.subscriptions => (const Color(0xFFECE8F1), const Color(0xFF5B4B78)),
    Category.groceries => (const Color(0xFFE3EFE9), const Color(0xFF0B5D44)),
    Category.dining => (const Color(0xFFF3E6E1), const Color(0xFF8A3F2A)),
    Category.shopping => (const Color(0xFFECEAE4), const Color(0xFF4A4A44)),
    Category.other => (const Color(0xFFECEAE4), const Color(0xFF4A4A44)),
  };
}

/// Icons a goal can wear. Stored by key so saved data survives icon changes.
const goalIcons = <String, IconData>{
  'laptop': Icons.laptop_mac_outlined,
  'travel': Icons.flight_takeoff_rounded,
  'shield': Icons.shield_outlined,
  'home': Icons.home_outlined,
  'gift': Icons.redeem_outlined,
  'study': Icons.school_outlined,
  'car': Icons.directions_car_outlined,
  'music': Icons.headphones_outlined,
};

class Goal {
  Goal({
    required this.id,
    required this.name,
    required this.icon,
    required this.targetCents,
    this.savedCents = 0,
    this.lockedUntil,
    required this.createdAt,
  });

  final String id;
  String name;
  String icon;
  int targetCents;
  int savedCents;
  DateTime? lockedUntil;
  final DateTime createdAt;

  IconData get iconData => goalIcons[icon] ?? Icons.savings_outlined;
  bool get isLocked => lockedUntil != null && lockedUntil!.isAfter(DateTime.now());
  int get daysLeftLocked => isLocked ? lockedUntil!.difference(DateTime.now()).inHours ~/ 24 + 1 : 0;
  bool get isReached => savedCents >= targetCents;
  double get progress => targetCents <= 0 ? 0 : (savedCents / targetCents).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'targetCents': targetCents,
    'savedCents': savedCents,
    'lockedUntil': lockedUntil?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
    id: j['id'] as String,
    name: j['name'] as String,
    icon: j['icon'] as String,
    targetCents: j['targetCents'] as int,
    savedCents: j['savedCents'] as int,
    lockedUntil: j['lockedUntil'] == null ? null : DateTime.parse(j['lockedUntil'] as String),
    createdAt: DateTime.parse(j['createdAt'] as String),
  );
}

/// One card payment and the spare change it moved into a goal.
class Purchase {
  Purchase({
    required this.id,
    required this.merchant,
    required this.category,
    required this.amountCents,
    required this.roundUpCents,
    required this.goalId,
    required this.date,
  });

  final String id;
  final String merchant;
  final Category category;
  final int amountCents;
  final int roundUpCents;
  final String? goalId;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'id': id,
    'merchant': merchant,
    'category': category.name,
    'amountCents': amountCents,
    'roundUpCents': roundUpCents,
    'goalId': goalId,
    'date': date.toIso8601String(),
  };

  factory Purchase.fromJson(Map<String, dynamic> j) => Purchase(
    id: j['id'] as String,
    merchant: j['merchant'] as String,
    category: Category.values.byName(j['category'] as String),
    amountCents: j['amountCents'] as int,
    roundUpCents: j['roundUpCents'] as int,
    goalId: j['goalId'] as String?,
    date: DateTime.parse(j['date'] as String),
  );
}

/// Quick picks in the "Log a payment" sheet. Every merchant here is made up.
class Preset {
  const Preset(this.merchant, this.category, this.amountCents);
  final String merchant;
  final Category category;
  final int amountCents;
}

const presets = [
  Preset('Brewlane Café', Category.coffee, 460),
  Preset('Northline Transit', Category.transport, 275),
  Preset('Hopcab', Category.transport, 1850),
  Preset('Reelbox', Category.subscriptions, 1299),
  Preset('Leaf & Co. Market', Category.groceries, 2735),
  Preset('Slice House', Category.dining, 1420),
  Preset('Thread Lab', Category.shopping, 3990),
];
