import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rubicsniben/data/f2l_data.dart';
import 'package:rubicsniben/data/patterns_data.dart';
import 'package:rubicsniben/main.dart';
import 'package:rubicsniben/models/cube_pattern.dart';
import 'package:rubicsniben/models/cube_simulator.dart';

void main() {
  test('PatternsData includes all 10 Step 3 OLLs and 21 PLLs with swap arrows', () {
    final olls = PatternsData.byStep(PatternStep.thirdLayerOll);
    expect(olls.length, 10);
    for (final oll in olls) {
      expect(oll.swapArrows.isNotEmpty, isTrue, reason: '${oll.name} arrows');
    }

    final plls = PatternsData.byStep(PatternStep.thirdLayerPll);
    expect(plls.length, 21);
    for (final pll in plls) {
      expect(pll.swapArrows.isNotEmpty, isTrue, reason: '${pll.name} arrows');
    }

    expect(F2lData.allCases.length, 41);
  });

  testWidgets(
    'Full 3x3 guide shows OrientationMiniCubeWidget and syncs ExpandedMoveScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(const RubicsNiBenApp());

      // Splash screen
      expect(find.text('本'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Home screen defaults to White base and shows 21 PLL Patterns badge
      expect(find.text('1st Layer — White Cross & Corners'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('21 PLL Patterns'), 200);
      expect(find.text('21 PLL Patterns'), findsOneWidget);

      // Open Step 4 (PLL), filter Edges Only, and open H-Perm
      await tester.tap(find.text('21 PLL Patterns'));
      await tester.pumpAndSettle();

      expect(find.text('Edges Only'), findsOneWidget);
      await tester.tap(find.text('Edges Only'));
      await tester.pumpAndSettle();
      expect(find.text('H-Perm'), findsOneWidget);

      await tester.ensureVisible(find.text('H-Perm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('H-Perm'));
      await tester.pumpAndSettle();

      // OrientationMiniCubeWidget is visible
      expect(find.text('WHICH SIDE FACES YOU'), findsOneWidget);
      expect(find.text('FRONT (Face You)'), findsOneWidget);
      expect(find.text('Moves (1 of 7)'), findsOneWidget);

      // Open Expanded Focus View via expand icon
      await tester.scrollUntilVisible(
        find.byIcon(Icons.open_in_full_rounded),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byIcon(Icons.open_in_full_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.open_in_full_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Move 1 of 7'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Move 2 of 7'), findsOneWidget);

      // Close Expanded Focus View and verify progress synced back
      await tester.tap(find.byIcon(Icons.close_fullscreen_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Moves (2 of 7)'), findsOneWidget);
    },
  );

  testWidgets('Cubing Dictionary opens, filters, and searches terms', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RubicsNiBenApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_book_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Cubing Dictionary'), findsOneWidget);
    expect(find.text('CFOP'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Permutation');
    await tester.pumpAndSettle();

    expect(find.text('PLL'), findsOneWidget);
    expect(find.text('Permutation of the Last Layer'), findsOneWidget);
    expect(find.text('CFOP'), findsNothing);
  });

  testWidgets('Cube Timer supports hold-release start, tap stop, hide time & log', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RubicsNiBenApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.timer_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Cube Timer'), findsOneWidget);
    expect(find.text('Solves (0)'), findsOneWidget);

    // Enable Hide Time
    await tester.tap(find.text('Hide Time'));
    await tester.pumpAndSettle();
    expect(find.text('Time Hidden'), findsOneWidget);

    // Long press >= 300ms and release to start
    final padCenter = tester.getCenter(find.text('Long press & release to start'));
    final gesture = await tester.startGesture(padCenter);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Ready! Release to start'), findsOneWidget);

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Solving...'), findsOneWidget);
    expect(find.text('Tap anywhere on screen to stop'), findsOneWidget);

    // Tap anywhere on screen to stop and log
    await tester.tapAt(const Offset(50, 50));
    await tester.pumpAndSettle();

    expect(find.text('Solves (1)'), findsOneWidget);
    expect(find.text('#1'), findsOneWidget);

    // Start a 2nd solve (verifies pointer tracking didn't get stuck after outside tap)
    final g2 = await tester.startGesture(padCenter);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Ready! Release to start'), findsOneWidget);
    await g2.up();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(const Offset(50, 50));
    await tester.pumpAndSettle();

    expect(find.text('Solves (2)'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
  });

  testWidgets('F2L 3D section opens 41 CubeSkills cases and detail view', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RubicsNiBenApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('F2L — First Two Layers (3D)'),
      200,
    );
    await tester.ensureVisible(find.text('F2L — First Two Layers (3D)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('F2L — First Two Layers (3D)'));
    await tester.pumpAndSettle();

    expect(find.text('F2L — 41 Cases (3D)'), findsOneWidget);
    expect(find.text('Basic Insert 1'), findsOneWidget);

    await tester.ensureVisible(find.text('Basic Insert 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Basic Insert 1'));
    await tester.pumpAndSettle();

    expect(find.text('Moves (1 of 4)'), findsOneWidget);
    expect(find.text('WHICH SIDE FACES YOU'), findsOneWidget);

    // Test Speed selector & Play button turn animation
    await tester.scrollUntilVisible(
      find.text('Play'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('2x'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2x'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Play'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Moves (1 of 4)'), findsNothing);
  });

  test('CubeSimulator 6x Sexy Move returns to starting state', () {
    final pattern = PatternsData.byStep(PatternStep.thirdLayerPll).first;
    final sim = CubeSimulator.fromPattern(pattern);
    final initialU = List<Color>.from(sim.u);
    final initialF = List<Color>.from(sim.f);

    for (var i = 0; i < 6; i++) {
      sim.applyMoves(['R', 'U', "R'", "U'"]);
    }

    expect(sim.u, initialU);
    expect(sim.f, initialF);
  });

  testWidgets('Move Dictionary searches M and animates 3D move', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RubicsNiBenApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Move Dictionary (3D)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Move Dictionary (3D)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move Dictionary (3D)'));
    await tester.pumpAndSettle();

    expect(find.text('Move Dictionary (3D)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Middle slice DOWN');
    await tester.pumpAndSettle();

    expect(find.text('M'), findsWidgets);
    expect(find.text('Middle slice DOWN'), findsWidgets);

    await tester.tap(find.text('Animate'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  });
}
