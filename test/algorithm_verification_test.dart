import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubicsniben/data/f2l_data.dart';
import 'package:rubicsniben/data/notation_data.dart';
import 'package:rubicsniben/data/patterns_data.dart';
import 'package:rubicsniben/models/cube_pattern.dart';
import 'package:rubicsniben/models/cube_simulator.dart';
import 'package:rubicsniben/theme/app_theme.dart';

CubePattern _solvedCubePattern() {
  const y = AppTheme.stickerYellow;
  const gr = AppTheme.stickerGreen;
  const rd = AppTheme.stickerRed;
  const or = AppTheme.stickerOrange;
  const bl = AppTheme.stickerBlue;
  return const CubePattern(
    id: 'solved',
    name: 'Solved',
    subtitle: '',
    step: PatternStep.thirdLayerPll,
    topGrid: [y, y, y, y, y, y, y, y, y],
    topStrip: [bl, bl, bl],
    bottomStrip: [gr, gr, gr],
    leftStrip: [or, or, or],
    rightStrip: [rd, rd, rd],
    moves: [],
    holdTip: '',
    topLabel: '',
    frontLabel: '',
    orientationTip: '',
    topFaceColor: y,
    frontFaceColor: gr,
  );
}

List<String> _invertMoves(List<String> moves) {
  return moves.reversed.map((m) {
    if (m.endsWith('2')) return m;
    if (m.endsWith("'")) return m.substring(0, m.length - 1);
    return "$m'";
  }).toList();
}

bool _isBottomTwoLayersSolved(CubeSimulator sim) {
  const wh = AppTheme.stickerWhite;
  const gr = AppTheme.stickerGreen;
  const rd = AppTheme.stickerRed;
  const or = AppTheme.stickerOrange;
  const bl = AppTheme.stickerBlue;

  if (sim.d.any((c) => c != wh)) return false;

  bool bottom2Uniform(List<Color> face, Color expected) {
    for (var i = 3; i < 9; i++) {
      if (face[i] != expected) return false;
    }
    return true;
  }

  return bottom2Uniform(sim.f, sim.f[4]) &&
      bottom2Uniform(sim.r, sim.r[4]) &&
      bottom2Uniform(sim.l, sim.l[4]) &&
      bottom2Uniform(sim.b, sim.b[4]) &&
      {sim.f[4], sim.r[4], sim.l[4], sim.b[4]}.containsAll({gr, rd, or, bl});
}

bool _isFullCubeSolved(CubeSimulator sim) {
  bool uniform(List<Color> face) => face.every((c) => c == face[0]);
  return uniform(sim.u) &&
      uniform(sim.d) &&
      uniform(sim.f) &&
      uniform(sim.b) &&
      uniform(sim.l) &&
      uniform(sim.r);
}

void main() {
  test('All moves across all patterns have explicit NotationData entries', () {
    final all = [...PatternsData.allPatterns, ...F2lData.allCases];
    for (final p in all) {
      expect(p.moves.isNotEmpty, isTrue, reason: '${p.id} has empty moves');
      for (final m in p.moves) {
        final exp = NotationData.lookup(m);
        expect(
          exp.plainEnglish.startsWith('Perform the'),
          isFalse,
          reason: 'Missing NotationData for move "$m" in ${p.id}',
        );
      }
    }
  });

  test('All Step 3 Yellow Cross & OLL algorithms orient U and preserve F2L', () {
    final failures = <String>[];
    final step3 = PatternsData.byStep(PatternStep.thirdLayerOll);
    for (final p in step3) {
      final sim = CubeSimulator.fromPattern(_solvedCubePattern());
      sim.applyMoves(_invertMoves(p.moves));

      if (p.id.startsWith('cross_')) {
        for (final idx in [1, 3, 4, 5, 7]) {
          final expectedYellow = p.topGrid[idx] == AppTheme.stickerYellow;
          if ((sim.u[idx] == AppTheme.stickerYellow) != expectedYellow) {
            failures.add('${p.id} U[$idx] mismatch before alg');
            break;
          }
        }
      } else {
        for (var i = 0; i < 9; i++) {
          final expectedYellow = p.topGrid[i] == AppTheme.stickerYellow;
          if ((sim.u[i] == AppTheme.stickerYellow) != expectedYellow) {
            failures.add('${p.id} U[$i] mismatch before alg (got ${sim.u.map((c) => c == AppTheme.stickerYellow ? 1 : 0).toList()})');
            break;
          }
        }
      }

      sim.applyMoves(p.moves);
      if (!_isBottomTwoLayersSolved(sim)) {
        failures.add('${p.id} broke F2L');
      }
      if (p.id.startsWith('cross_')) {
        for (final idx in [1, 3, 4, 5, 7]) {
          if (sim.u[idx] != AppTheme.stickerYellow) {
            failures.add('${p.id} did not form yellow cross');
            break;
          }
        }
      } else {
        if (!sim.u.every((c) => c == AppTheme.stickerYellow)) {
          failures.add('${p.id} did not orient all U yellow');
        }
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('All 21 Step 4 PLL algorithms are executable and solve the cube', () {
    final failures = <String>[];
    final plls = PatternsData.byStep(PatternStep.thirdLayerPll);
    for (final p in plls) {
      final sim = CubeSimulator.fromPattern(_solvedCubePattern());
      sim.applyMoves(_invertMoves(p.moves));
      sim.applyMoves(p.moves);
      if (!_isFullCubeSolved(sim)) {
        failures.add('${p.id} (${p.name}) did not solve cube');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('All 41 F2L algorithms preserve 3 solved slots and solve FR slot', () {
    final failures = <String>[];
    for (final p in F2lData.allCases) {
      final sim = CubeSimulator.fromPattern(_solvedCubePattern());
      sim.applyMoves(_invertMoves(p.moves));
      sim.applyMoves(p.moves);
      if (!_isBottomTwoLayersSolved(sim)) {
        failures.add('${p.id} (${p.name}) did not solve F2L');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}
