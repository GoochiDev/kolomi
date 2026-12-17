// Draws the app icon (the Kolomi jar mark on brand green) at 1024x1024.
// Run: flutter test --update-goldens test/app_icon_test.dart
@Tags(['screenshots'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:kolomi/theme.dart';
import 'package:kolomi/widgets/parts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('app icon', (t) async {
    t.view.physicalSize = const Size(1024, 1024);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: K.brand,
          child: Center(child: KolomiMark(size: 520, color: Colors.white, cutout: K.brand, showWord: false)),
        ),
      ),
    );
    await t.pumpAndSettle();
    await expectLater(find.byType(ColoredBox), matchesGoldenFile('shots/app-icon.png'));
  });
}
