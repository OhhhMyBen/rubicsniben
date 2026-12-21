import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rubicsniben/main.dart';

void main() {
  testWidgets('Rubics ni Ben splash transitions to HomeShell tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const RubicsNiBenApp());

    expect(find.text('Rubics ni Ben'), findsOneWidget);

    // Wait for the 2s splash timer and 450ms fade transition.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Rubics ni Ben'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });
}
