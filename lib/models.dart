import 'package:material_ui/material_ui.dart';

import 'theme.dart';

enum Category { coffee, ride, streaming, food, shopping, other }

extension CategoryLook on Category {
  String get emoji => const {
    Category.coffee: '☕',
    Category.ride: '🚕',
    Category.streaming: '📺',
    Category.food: '🥑',
    Category.shopping: '🛍️',
    Category.other: '💳',
  }[this]!;

  String get label => name[0].toUpperCase() + name.substring(1);

  Color get tint => switch (this) {
    Category.coffee || Category.other => K.sun.withValues(alpha: 0.45),
    Category.ride || Category.shopping => K.coral.withValues(alpha: 0.3),
    Category.streaming || Category.food => K.leaf.withValues(alpha: 0.22),
  };
}

class Goal {
  Goal({
    required this.id,
    required this.name,
    required this.emoji,
    required this.targetCents,
    this.savedCents = 0,
    this.lockedUntil,
    required this.createdAt,
  });

  final String id;
  String name;
  String emoji;
  int targetCents;
  int savedCents;
  DateTime? lockedUntil;
  final DateTime createdAt;

  bool get isLocked => lockedUntil != null && lockedUntil!.isAfter(DateTime.now());
  int get daysLeftLocked => isLocked ? lockedUntil!.difference(DateTime.now()).inHours ~/ 24 + 1 : 0;
  bool get isReached => savedCents >= targetCents;
  double get progress => targetCents <= 0 ? 0 : (savedCents / targetCents).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'targetCents': targetCents,
    'savedCents': savedCents,
    'lockedUntil': lockedUntil?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
    id: j['id'] as String,
    name: j['name'] as String,
    emoji: j['emoji'] as String,
    targetCents: j['targetCents'] as int,
    savedCents: j['savedCents'] as int,
    lockedUntil: j['lockedUntil'] == null ? null : DateTime.parse(j['lockedUntil'] as String),
    createdAt: DateTime.parse(j['createdAt'] as String),
  );
}

/// One purchase and the spare change it dropped into a jar.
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

/// Quick picks in the "Add a purchase" sheet. Every merchant here is made up.
class Preset {
  const Preset(this.merchant, this.category, this.amountCents);
  final String merchant;
  final Category category;
  final int amountCents;
}

const presets = [
  Preset('Brewlane Café', Category.coffee, 460),
  Preset('Hopcab ride', Category.ride, 1850),
  Preset('Reelbox', Category.streaming, 1299),
  Preset('Leaf & Co. Market', Category.food, 2735),
  Preset('Slice House', Category.food, 1420),
  Preset('Thread Lab', Category.shopping, 3990),
];
