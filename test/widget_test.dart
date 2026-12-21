import 'package:flutter_test/flutter_test.dart';

import 'package:rubicsniben/main.dart';

void main() {
  testWidgets('Splash transitions to Home and navigates through patterns', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RubicsNiBenApp());

    // Splash screen shows app title
    expect(find.text('Rubics ni Ben'), findsOneWidget);
    expect(find.text('Last-Layer 2D Pattern Guide'), findsOneWidget);

    // Wait for 2s timer + 450ms fade transition
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Home screen renders header, notation button, and 3 step cards
    expect(
      find.text('Match your top layer pattern to finish your cube.'),
      findsOneWidget,
    );
    expect(find.text('What do R, U, F mean?'), findsOneWidget);
    expect(find.text('Make the Yellow Cross'), findsOneWidget);
    expect(find.text('Turn Top All Yellow'), findsOneWidget);
    expect(find.text('Match Side Colors & Finish'), findsOneWidget);

    // Open Step 2 (OLL - 7 Patterns)
    await tester.tap(find.text('Turn Top All Yellow'));
    await tester.pumpAndSettle();
    expect(find.text('Sune'), findsOneWidget);
    expect(find.text('7 moves'), findsWidgets);

    // Open Sune detail screen and step through moves
    await tester.tap(find.text('Sune'));
    await tester.pumpAndSettle();
    expect(find.text('Moves (1 of 7)'), findsOneWidget);
    expect(find.text('Next Move'), findsOneWidget);

    await tester.ensureVisible(find.text('Next Move'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next Move'));
    await tester.pumpAndSettle();
    expect(find.text('Moves (2 of 7)'), findsOneWidget);
  });
}
