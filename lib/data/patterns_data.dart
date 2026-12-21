import 'package:flutter/material.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';

class PatternsData {
  static const Color _y = AppTheme.stickerYellow;
  static const Color _g = AppTheme.stickerUnsolved;
  static const Color _r = AppTheme.stickerRed;
  static const Color _o = AppTheme.stickerOrange;
  static const Color _gr = AppTheme.stickerGreen;
  static const Color _b = AppTheme.stickerBlue;

  /// Helper to build a 3x3 top grid where indices in [yellowIndices] are Yellow.
  static List<Color> _top(Set<int> yellowIndices) {
    return List<Color>.generate(
      9,
      (i) => yellowIndices.contains(i) ? _y : _g,
    );
  }

  /// Helper to build a 3-sticker strip where indices in [yellowIndices] are Yellow.
  static List<Color> _strip(Set<int> yellowIndices) {
    return List<Color>.generate(
      3,
      (i) => yellowIndices.contains(i) ? _y : _g,
    );
  }

  static List<CubePattern> byStep(PatternStep step) {
    return allPatterns.where((p) => p.step == step).toList();
  }

  static final List<CubePattern> allPatterns = [
    // =========================================================================
    // STEP 1: MAKE THE YELLOW CROSS (Beginner Setup)
    // =========================================================================
    CubePattern(
      id: 'cross_dot',
      name: 'Dot',
      subtitle: 'No yellow edges on top',
      step: PatternStep.yellowCross,
      topGrid: _top({4}),
      topStrip: _strip({1}),
      bottomStrip: _strip({1}),
      leftStrip: _strip({1}),
      rightStrip: _strip({1}),
      moves: ['F', 'R', 'U', "R'", "U'", "F'", 'U2', 'F', 'U', 'R', "U'", "R'", "F'"],
      holdTip: 'Only the center sticker is yellow. Hold the cube from any side.',
    ),
    CubePattern(
      id: 'cross_l_shape',
      name: 'L-Shape',
      subtitle: '9 o’clock yellow corner',
      step: PatternStep.yellowCross,
      topGrid: _top({1, 3, 4}),
      topStrip: _strip({}),
      bottomStrip: _strip({1}),
      leftStrip: _strip({}),
      rightStrip: _strip({1}),
      moves: ['F', 'U', 'R', "U'", "R'", "F'"],
      holdTip: 'Hold the yellow L-shape in the back-left corner (like 9 o’clock).',
    ),
    CubePattern(
      id: 'cross_line',
      name: 'Horizontal Line',
      subtitle: 'Straight line across middle',
      step: PatternStep.yellowCross,
      topGrid: _top({3, 4, 5}),
      topStrip: _strip({1}),
      bottomStrip: _strip({1}),
      leftStrip: _strip({}),
      rightStrip: _strip({}),
      moves: ['F', 'R', 'U', "R'", "U'", "F'"],
      holdTip: 'Hold the yellow line horizontally (left to right), never front to back.',
    ),

    // =========================================================================
    // STEP 2: TURN TOP ALL YELLOW (OLL — 7 Patterns)
    // =========================================================================
    CubePattern(
      id: 'oll_sune',
      name: 'Sune',
      subtitle: 'Fish pointing bottom-left',
      step: PatternStep.oll,
      topGrid: _top({1, 3, 4, 5, 6, 7}),
      topStrip: _strip({0}),
      bottomStrip: _strip({2}),
      leftStrip: _strip({}),
      rightStrip: _strip({0}),
      moves: ['R', 'U', "R'", 'U', 'R', 'U2', "R'"],
      holdTip: 'Hold the single yellow corner at the front-left before starting.',
    ),
    CubePattern(
      id: 'oll_antisune',
      name: 'Antisune',
      subtitle: 'Fish pointing top-right',
      step: PatternStep.oll,
      topGrid: _top({1, 2, 3, 4, 5, 7}),
      topStrip: _strip({0}),
      bottomStrip: _strip({2}),
      leftStrip: _strip({2}),
      rightStrip: _strip({}),
      moves: ['R', 'U2', "R'", "U'", 'R', "U'", "R'"],
      holdTip: 'Hold the single yellow corner at the back-right before starting.',
    ),
    CubePattern(
      id: 'oll_h',
      name: 'H (Double Headlights)',
      subtitle: 'Cross with front & back pairs',
      step: PatternStep.oll,
      topGrid: _top({1, 3, 4, 5, 7}),
      topStrip: _strip({0, 2}),
      bottomStrip: _strip({0, 2}),
      leftStrip: _strip({}),
      rightStrip: _strip({}),
      moves: ['R', 'U', "R'", 'U', 'R', "U'", "R'", 'U', 'R', 'U2', "R'"],
      holdTip: 'Hold the cube so the two pairs of yellow headlights face front and back.',
    ),
    CubePattern(
      id: 'oll_pi',
      name: 'Pi (Bruno)',
      subtitle: 'Headlights on the left',
      step: PatternStep.oll,
      topGrid: _top({1, 3, 4, 5, 7}),
      topStrip: _strip({2}),
      bottomStrip: _strip({2}),
      leftStrip: _strip({0, 2}),
      rightStrip: _strip({}),
      moves: ['R', 'U2', 'R2', "U'", 'R2', "U'", 'R2', 'U2', 'R'],
      holdTip: 'Hold the two yellow headlights on the LEFT side.',
    ),
    CubePattern(
      id: 'oll_u',
      name: 'U (Headlights)',
      subtitle: 'Two back corners solved',
      step: PatternStep.oll,
      topGrid: _top({0, 1, 2, 3, 4, 5, 7}),
      topStrip: _strip({}),
      bottomStrip: _strip({0, 2}),
      leftStrip: _strip({}),
      rightStrip: _strip({}),
      moves: ['R2', 'D', "R'", 'U2', 'R', "D'", "R'", 'U2', "R'"],
      holdTip: 'Hold the two solved yellow corners in the back, headlights facing you.',
    ),
    CubePattern(
      id: 'oll_t',
      name: 'T (Chameleon)',
      subtitle: 'Right corners solved',
      step: PatternStep.oll,
      topGrid: _top({1, 2, 3, 4, 5, 7, 8}),
      topStrip: _strip({0}),
      bottomStrip: _strip({0}),
      leftStrip: _strip({}),
      rightStrip: _strip({}),
      moves: ['r', 'U', "R'", "U'", "r'", 'F', 'R', "F'"],
      holdTip: 'Hold the two solved yellow corners on the RIGHT side.',
    ),
    CubePattern(
      id: 'oll_l',
      name: 'L (Bowtie)',
      subtitle: 'Diagonal corners solved',
      step: PatternStep.oll,
      topGrid: _top({0, 1, 3, 4, 5, 7, 8}),
      topStrip: _strip({}),
      bottomStrip: _strip({0}),
      leftStrip: _strip({}),
      rightStrip: _strip({0}),
      moves: ["F'", 'r', 'U', "R'", "U'", "r'", 'F', 'R'],
      holdTip: 'Hold one yellow side sticker at the front-left facing you, and one at back-right.',
    ),

    // =========================================================================
    // STEP 3: MATCH SIDE COLORS & FINISH (PLL — 6 Patterns)
    // =========================================================================
    CubePattern(
      id: 'pll_t',
      name: 'Adjacent Corner Swap',
      subtitle: 'T-Perm • Headlights on left',
      step: PatternStep.pll,
      topGrid: _top({0, 1, 2, 3, 4, 5, 6, 7, 8}),
      topStrip: const [_r, _r, _gr],
      bottomStrip: const [_gr, _gr, _b],
      leftStrip: const [_o, _b, _o],
      rightStrip: const [_b, _o, _r],
      moves: ['R', 'U', "R'", "U'", "R'", 'F', 'R2', "U'", "R'", "U'", 'R', 'U', "R'", "F'"],
      holdTip: 'Hold the matching corner headlights on the LEFT side.',
      swapHint: 'Swaps right corners & left-right edges',
    ),
    CubePattern(
      id: 'pll_y',
      name: 'Diagonal Corner Swap',
      subtitle: 'Y-Perm • Solved block front-left',
      step: PatternStep.pll,
      topGrid: _top({0, 1, 2, 3, 4, 5, 6, 7, 8}),
      topStrip: const [_r, _b, _gr],
      bottomStrip: const [_gr, _gr, _b],
      leftStrip: const [_o, _o, _o],
      rightStrip: const [_b, _r, _r],
      moves: ['F', 'R', "U'", "R'", "U'", 'R', 'U', "R'", "F'", 'R', 'U', "R'", "U'", "R'", 'F', 'R', "F'"],
      holdTip: 'Hold the solved 2x1 corner-edge block at the front-left.',
      swapHint: 'Swaps front-right & back-left corners',
    ),
    CubePattern(
      id: 'pll_ua',
      name: '3-Edge Counter-Clockwise',
      subtitle: 'Ua-Perm • Solved bar in back',
      step: PatternStep.pll,
      topGrid: _top({0, 1, 2, 3, 4, 5, 6, 7, 8}),
      topStrip: const [_b, _b, _b],
      bottomStrip: const [_gr, _r, _gr],
      leftStrip: const [_o, _gr, _o],
      rightStrip: const [_r, _o, _r],
      moves: ['R', "U'", 'R', 'U', 'R', 'U', 'R', "U'", "R'", "U'", 'R2'],
      holdTip: 'Hold the fully solved solid color bar at the BACK.',
      swapHint: 'Cycles Front → Right → Left edges',
    ),
    CubePattern(
      id: 'pll_ub',
      name: '3-Edge Clockwise',
      subtitle: 'Ub-Perm • Solved bar in back',
      step: PatternStep.pll,
      topGrid: _top({0, 1, 2, 3, 4, 5, 6, 7, 8}),
      topStrip: const [_b, _b, _b],
      bottomStrip: const [_gr, _o, _gr],
      leftStrip: const [_o, _r, _o],
      rightStrip: const [_r, _gr, _r],
      moves: ['R2', 'U', 'R', 'U', "R'", "U'", "R'", "U'", "R'", 'U', "R'"],
      holdTip: 'Hold the fully solved solid color bar at the BACK.',
      swapHint: 'Cycles Front → Left → Right edges',
    ),
    CubePattern(
      id: 'pll_h',
      name: 'Opposite Edge Swap',
      subtitle: 'H-Perm • All corners solved',
      step: PatternStep.pll,
      topGrid: _top({0, 1, 2, 3, 4, 5, 6, 7, 8}),
      topStrip: const [_b, _gr, _b],
      bottomStrip: const [_gr, _b, _gr],
      leftStrip: const [_o, _r, _o],
      rightStrip: const [_r, _o, _r],
      moves: ['M2', 'U', 'M2', 'U2', 'M2', 'U', 'M2'],
      holdTip: 'All corners are solved. Hold the cube from any angle.',
      swapHint: 'Swaps Front ↔ Back and Left ↔ Right edges',
    ),
    CubePattern(
      id: 'pll_z',
      name: 'Adjacent Edge Swap',
      subtitle: 'Z-Perm • All corners solved',
      step: PatternStep.pll,
      topGrid: _top({0, 1, 2, 3, 4, 5, 6, 7, 8}),
      topStrip: const [_b, _o, _b],
      bottomStrip: const [_gr, _r, _gr],
      leftStrip: const [_o, _b, _o],
      rightStrip: const [_r, _gr, _r],
      moves: ['M2', 'U', 'M2', 'U', "M'", 'U2', 'M2', 'U2', "M'", 'U2'],
      holdTip: 'Hold the cube so the Front and Right edges need to swap.',
      swapHint: 'Swaps Front ↔ Right and Back ↔ Left edges',
    ),
  ];
}
