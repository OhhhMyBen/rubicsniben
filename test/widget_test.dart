import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rubicsniben/main.dart';

void main() {
  testWidgets(
    'Full 3x3 guide shows OrientationMiniCubeWidget and syncs ExpandedMoveScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(const RubicsNiBenApp());

      // Splash screen
      expect(find.text('Rubics ni Ben'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Home screen defaults to White base
      expect(find.text('1st Layer — White Cross & Corners'), findsOneWidget);
      expect(find.text('3rd Layer — Make Top All Yellow'), findsOneWidget);

      // Open Step 1, filter Fix Mistakes, and open Flipped Cross Edge Fix
      await tester.tap(find.text('1st Layer — White Cross & Corners'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fix Mistakes'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Flipped Cross Edge Fix'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Flipped Cross Edge Fix'));
      await tester.pumpAndSettle();

      // OrientationMiniCubeWidget is visible
      expect(find.text('WHICH SIDE FACES YOU'), findsOneWidget);
      expect(find.text('FRONT (Face You)'), findsOneWidget);
      expect(find.text('Moves (1 of 4)'), findsOneWidget);

      // Open Expanded Focus View via expand icon
      await tester.scrollUntilVisible(
        find.byIcon(Icons.open_in_full_rounded),
        200,
      );
      await tester.tap(find.byIcon(Icons.open_in_full_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Move 1 of 4'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Move 2 of 4'), findsOneWidget);

      // Close Expanded Focus View and verify progress synced back
      await tester.tap(find.byIcon(Icons.close_fullscreen_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Moves (2 of 4)'), findsOneWidget);
    },
  );
}
