import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rubicsniben/main.dart';

void main() {
  testWidgets('Full 3x3 guide defaults to White base and supports Settings', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RubicsNiBenApp());

    // Splash screen
    expect(find.text('Rubics ni Ben'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Home screen defaults to White base
    expect(find.text('1st Layer — White Cross & Corners'), findsOneWidget);
    expect(find.text('3rd Layer — Make Top All Yellow'), findsOneWidget);

    // Open Settings and change Theme to Light and Base Color to Green
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings & Preferences'), findsOneWidget);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Green'));
    await tester.pumpAndSettle();

    // Close Settings sheet
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    // Verify base color updated to Green (with Blue top)
    expect(find.text('1st Layer — Green Cross & Corners'), findsOneWidget);
    expect(find.text('3rd Layer — Make Top All Blue'), findsOneWidget);

    // Open Step 1, filter Fix Mistakes, and step through moves
    await tester.tap(find.text('1st Layer — Green Cross & Corners'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fix Mistakes'));
    await tester.pumpAndSettle();
    expect(find.text('Flipped Cross Edge Fix'), findsOneWidget);

    await tester.ensureVisible(find.text('Flipped Cross Edge Fix'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flipped Cross Edge Fix'));
    await tester.pumpAndSettle();
    expect(find.text('Moves (1 of 4)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Next Move'), 200);
    await tester.tap(find.text('Next Move'));
    await tester.pumpAndSettle();
    expect(find.text('Moves (2 of 4)'), findsOneWidget);
  });
}
