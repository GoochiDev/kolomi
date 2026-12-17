// Draws the app icon (the smiling jar) at 1024x1024.
// Run: flutter test --update-goldens test/app_icon_test.dart
@Tags(['screenshots'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:kolomi/theme.dart';
import 'package:kolomi/widgets/jar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('app icon', (t) async {
    t.view.physicalSize = const Size(1024, 1024);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: K.sun,
        child: Center(child: Padding(padding: EdgeInsets.only(top: 40), child: Jar(fill: 0.55, size: 640))),
      ),
    ));
    await t.pumpAndSettle();
    await expectLater(find.byType(ColoredBox), matchesGoldenFile('shots/app-icon.png'));
  });
}
