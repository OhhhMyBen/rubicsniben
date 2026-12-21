import 'package:flutter_test/flutter_test.dart';

import 'package:rubicsniben/main.dart';

void main() {
  testWidgets('Full 3x3 guide navigates steps, filters fixes, and steps moves', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RubicsNiBenApp());

    // Splash screen shows app title
    expect(find.text('Rubics ni Ben'), findsOneWidget);
    expect(find.text('Full 3x3 2D Cube Guide'), findsOneWidget);

    // Wait for 2s timer + 450ms fade transition
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Home screen renders header, notation button, and 4 step cards
    expect(find.text('Solve your 3x3 cube step by step.'), findsOneWidget);
    expect(find.text('What do R, U, F mean?'), findsOneWidget);
    expect(find.text('1st Layer — White Cross & Corners'), findsOneWidget);
    expect(find.text('2nd Layer — Middle Row Edges'), findsOneWidget);
    expect(find.text('3rd Layer — Make Top All Yellow'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('3rd Layer — Match Sides & Finish'),
      200,
    );
    expect(find.text('3rd Layer — Match Sides & Finish'), findsOneWidget);

    // Scroll back up and open Step 1 (1st Layer) to test Fix Mistakes filter
    await tester.scrollUntilVisible(
      find.text('1st Layer — White Cross & Corners'),
      -200,
    );
    await tester.tap(find.text('1st Layer — White Cross & Corners'));
    await tester.pumpAndSettle();
    expect(find.text('Fix Mistakes'), findsOneWidget);
    expect(find.text('White Cross — Basic Tip'), findsOneWidget);

    await tester.tap(find.text('Fix Mistakes'));
    await tester.pumpAndSettle();
    expect(find.text('Flipped Cross Edge Fix'), findsOneWidget);
    expect(find.text('White Cross — Basic Tip'), findsNothing);

    // Open Flipped Cross Edge Fix detail screen and step through moves
    await tester.ensureVisible(find.text('Flipped Cross Edge Fix'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flipped Cross Edge Fix'));
    await tester.pumpAndSettle();
    expect(find.text('FIX STUCK / FLIPPED PIECE'), findsOneWidget);
    expect(find.text('Moves (1 of 4)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Next Move'), 200);
    await tester.tap(find.text('Next Move'));
    await tester.pumpAndSettle();
    expect(find.text('Moves (2 of 4)'), findsOneWidget);
  });
}
