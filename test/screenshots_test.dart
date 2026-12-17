// Renders each screen to a PNG for the portfolio and the explainer.
// Run: flutter test --update-goldens --tags screenshots
@Tags(['screenshots'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kolomi/screens/goal_detail.dart';
import 'package:kolomi/screens/onboarding.dart';
import 'package:kolomi/screens/shell.dart';
import 'package:kolomi/store.dart';
import 'package:kolomi/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFont(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) return;
  final loader = FontLoader(family)..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  await loader.load();
}

void main() {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final emojiFont = Platform.environment['EMOJI_FONT'] ?? '';

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await _loadFont('MaterialIcons', '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await _loadFont('Noto Color Emoji', emojiFont);
  });

  Future<KolomiStore> freshStore(WidgetTester t, {bool onboarded = true}) async {
    SharedPreferences.setMockInitialValues({});
    final store = KolomiStore();
    await t.runAsync(store.load);
    if (onboarded) store.finishOnboarding('Ada');
    return store;
  }

  Future<void> show(WidgetTester t, KolomiStore store, Widget home) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      StoreScope(
        store: store,
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: kolomiTheme(), home: home),
      ),
    );
    await t.runAsync(() => GoogleFonts.pendingFonts());
    await t.pumpAndSettle();
  }

  Future<void> snap(String name) => expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));

  testWidgets('01 welcome', (t) async {
    await show(t, await freshStore(t, onboarded: false), const OnboardingScreen());
    await snap('01-welcome');
  });

  testWidgets('02 home', (t) async {
    await show(t, await freshStore(t), const HomeShell());
    await snap('02-home');
  });

  testWidgets('03 add purchase and round-up', (t) async {
    await show(t, await freshStore(t), const HomeShell());
    await t.tap(find.text('Add purchase'));
    await t.pumpAndSettle();
    await snap('03-add-purchase');
    await t.tap(find.text('Pay \$4.60'));
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await snap('04-round-up');
  });

  testWidgets('05 activity', (t) async {
    await show(t, await freshStore(t), const HomeShell());
    await t.tap(find.text('Activity'));
    await t.pumpAndSettle();
    await snap('05-activity');
  });

  testWidgets('06 goals', (t) async {
    await show(t, await freshStore(t), const HomeShell());
    await t.tap(find.text('Goals'));
    await t.pumpAndSettle();
    await snap('06-goals');
  });

  testWidgets('07 locked goal', (t) async {
    await show(t, await freshStore(t), const GoalDetailScreen(goalId: 'goal-trip'));
    await snap('07-locked-goal');
  });

  testWidgets('08 settings', (t) async {
    await show(t, await freshStore(t), const HomeShell());
    await t.tap(find.text('Settings'));
    await t.pumpAndSettle();
    await snap('08-settings');
  });
}
