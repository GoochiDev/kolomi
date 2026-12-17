import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'demo_data.dart';
import 'models.dart';
import 'money.dart';

/// Holds everything the app shows and saves it on the device.
/// Screens read it with `KolomiStore.of(context)` and rebuild when it changes.
class KolomiStore extends ChangeNotifier {
  static const _storageKey = 'kolomi_state_v2';

  bool loaded = false;
  bool onboarded = false;
  String userName = 'Ada';
  int multiplier = 1;
  String? activeGoalId;
  int looseChangeCents = 0; // round-ups made while no goal was active
  List<Goal> goals = [];
  List<Purchase> purchases = [];

  static KolomiStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  // ---------- reading ----------

  Goal? get activeGoal => goals.where((g) => g.id == activeGoalId).firstOrNull;

  Goal? goalById(String id) => goals.where((g) => g.id == id).firstOrNull;

  int get totalSavedCents => goals.fold(looseChangeCents, (s, g) => s + g.savedCents);

  List<Purchase> get thisWeek {
    final since = DateTime.now().subtract(const Duration(days: 7));
    return purchases.where((p) => p.date.isAfter(since)).toList();
  }

  int get weekRoundUpCents => thisWeek.fold(0, (s, p) => s + p.roundUpCents);
  int get weekSpentCents => thisWeek.fold(0, (s, p) => s + p.amountCents);

  /// Round-ups for each of the last 7 days, oldest first.
  List<(String, int)> get lastSevenDays {
    final now = DateTime.now();
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return [
      for (var i = 6; i >= 0; i--)
        () {
          final day = DateTime(now.year, now.month, now.day - i);
          final next = day.add(const Duration(days: 1));
          final total = purchases.where((p) => !p.date.isBefore(day) && p.date.isBefore(next)).fold(0, (s, p) => s + p.roundUpCents);
          return (letters[day.weekday - 1], total);
        }(),
    ];
  }

  int get todayRoundUpCents {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return purchases.where((p) => !p.date.isBefore(start)).fold(0, (s, p) => s + p.roundUpCents);
  }

  List<Purchase> get last30 {
    final since = DateTime.now().subtract(const Duration(days: 30));
    return purchases.where((p) => p.date.isAfter(since)).toList();
  }

  int get monthRoundUpCents => last30.fold(0, (s, p) => s + p.roundUpCents);

  /// Total saved at the end of each of the last [days] days, oldest first.
  List<int> savingsSeries([int days = 30]) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (var i = days - 1; i >= 0; i--)
        () {
          final end = today.subtract(Duration(days: i - 1));
          final later = purchases.where((p) => !p.date.isBefore(end)).fold(0, (s, p) => s + p.roundUpCents);
          return totalSavedCents - later;
        }(),
    ];
  }

  /// Round-ups into one goal for each of the last [weeks] weeks, oldest first.
  List<int> weeklyIntoGoal(String goalId, [int weeks = 5]) {
    final now = DateTime.now();
    return [
      for (var i = weeks - 1; i >= 0; i--)
        () {
          final end = now.subtract(Duration(days: 7 * i));
          final start = end.subtract(const Duration(days: 7));
          return purchases
              .where((p) => p.goalId == goalId && p.date.isAfter(start) && !p.date.isAfter(end))
              .fold(0, (s, p) => s + p.roundUpCents);
        }(),
    ];
  }

  /// Where the most spare change came from in the last 30 days.
  (Category, int)? get topCategory {
    final totals = <Category, int>{};
    for (final p in last30) {
      totals[p.category] = (totals[p.category] ?? 0) + p.roundUpCents;
    }
    if (totals.isEmpty) return null;
    final best = totals.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return (best.key, best.value);
  }

  // ---------- changing ----------

  /// Records a purchase and drops its round-up into the active jar.
  Purchase addPurchase({required String merchant, required Category category, required int amountCents}) {
    final goal = activeGoal;
    final purchase = Purchase(
      id: 'p-${DateTime.now().microsecondsSinceEpoch}',
      merchant: merchant,
      category: category,
      amountCents: amountCents,
      roundUpCents: roundUp(amountCents, multiplier),
      goalId: goal?.id,
      date: DateTime.now(),
    );
    purchases.insert(0, purchase);
    if (goal != null) {
      goal.savedCents += purchase.roundUpCents;
    } else {
      looseChangeCents += purchase.roundUpCents;
    }
    _changed();
    return purchase;
  }

  Goal createGoal({required String name, required String icon, required int targetCents}) {
    final goal = Goal(
      id: 'g-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      icon: icon,
      targetCents: targetCents,
      savedCents: looseChangeCents,
      createdAt: DateTime.now(),
    );
    looseChangeCents = 0;
    goals.add(goal);
    activeGoalId ??= goal.id;
    _changed();
    return goal;
  }

  void setActiveGoal(String id) {
    activeGoalId = id;
    _changed();
  }

  /// Locks a jar so its money can't be moved out early. There is no early unlock.
  void lockGoal(String id, Duration duration) {
    goalById(id)?.lockedUntil = DateTime.now().add(duration);
    _changed();
  }

  /// Moves a jar's savings back to spending. Only works when the jar isn't locked.
  int moveToSpending(String id) {
    final goal = goalById(id);
    if (goal == null || goal.isLocked) return 0;
    final amount = goal.savedCents;
    goal.savedCents = 0;
    goal.lockedUntil = null;
    _changed();
    return amount;
  }

  void deleteGoal(String id) {
    final goal = goalById(id);
    if (goal == null || goal.isLocked) return;
    looseChangeCents += goal.savedCents;
    goals.remove(goal);
    if (activeGoalId == id) activeGoalId = goals.firstOrNull?.id;
    _changed();
  }

  void setMultiplier(int value) {
    multiplier = value.clamp(1, 3);
    _changed();
  }

  void finishOnboarding(String name) {
    userName = name.trim().isEmpty ? 'Ada' : name.trim();
    onboarded = true;
    _changed();
  }

  /// Puts the demo back to its first-week data.
  void resetDemo() {
    _seed();
    onboarded = true;
    _changed();
  }

  // ---------- saving ----------

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      _seed();
    } else {
      try {
        _fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seed(); // saved data from an older version: start fresh
      }
    }
    loaded = true;
    notifyListeners();
  }

  void _seed() {
    final demo = DemoData.create();
    goals = demo.goals;
    purchases = demo.purchases;
    activeGoalId = goals.first.id;
    multiplier = 1;
    looseChangeCents = 0;
  }

  void _changed() {
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setString(_storageKey, jsonEncode(_toJson())));
  }

  Map<String, dynamic> _toJson() => {
    'onboarded': onboarded,
    'userName': userName,
    'multiplier': multiplier,
    'activeGoalId': activeGoalId,
    'looseChangeCents': looseChangeCents,
    'goals': goals.map((g) => g.toJson()).toList(),
    'purchases': purchases.map((p) => p.toJson()).toList(),
  };

  void _fromJson(Map<String, dynamic> j) {
    onboarded = j['onboarded'] as bool;
    userName = j['userName'] as String;
    multiplier = j['multiplier'] as int;
    activeGoalId = j['activeGoalId'] as String?;
    looseChangeCents = j['looseChangeCents'] as int;
    goals = (j['goals'] as List).map((e) => Goal.fromJson(e as Map<String, dynamic>)).toList();
    purchases = (j['purchases'] as List).map((e) => Purchase.fromJson(e as Map<String, dynamic>)).toList();
  }
}

/// Makes the store available to every screen below it.
class StoreScope extends InheritedNotifier<KolomiStore> {
  const StoreScope({super.key, required KolomiStore store, required super.child}) : super(notifier: store);
}
