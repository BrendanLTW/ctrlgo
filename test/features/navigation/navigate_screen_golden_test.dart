@Tags(['golden'])
library;

import 'package:ctrlgo/features/navigation/presentation/navigate_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigate_screen_test.dart' show navigateFixture;

void main() {
  for (final b in Brightness.values) {
    testWidgets('Navigate, ${b.name}', (tester) async {
      await navigateFixture(tester, brightness: b);
      // Icons are SVGs decoded off the frame: let them in.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(NavigateScreen),
        matchesGoldenFile('goldens/navigate_${b.name}.png'),
      );
    });
  }
}
