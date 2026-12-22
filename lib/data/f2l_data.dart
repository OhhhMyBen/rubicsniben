import 'package:flutter/material.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';

/// All 41 standard F2L cases from Feliks Zemdegs & Andy Klise's CubeSkills F2L PDF.
class F2lData {
  static const Color _w = AppTheme.stickerWhite;
  static const Color _y = AppTheme.stickerYellow;
  static const Color _g = AppTheme.stickerUnsolved;
  static const Color _r = AppTheme.stickerRed;
  static const Color _gr = AppTheme.stickerGreen;

  static const List<String> groups = [
    'All',
    'Basic Inserts',
    'F2L Case 1',
    'F2L Case 2',
    'F2L Case 3',
    'Incorrectly Connected',
    'Corner in Place',
    'Edge in Place',
    'Both in Place',
  ];

  /// Helper to build a 3D F2L [CubePattern] with Top (U), Front (F), and Right (R) faces.
  ///
  /// [u0..u8] = Top face (row-major, center u4 = Yellow)
  /// [f0..f2] = Front top-row stickers; bottom 2 rows default to solved Green with FR slot.
  /// [r0..r2] = Right top-row stickers; bottom 2 rows default to solved Red with FR slot.
  static CubePattern _f2l({
    required String id,
    required String name,
    required String group,
    required List<String> moves,
    String? altAlgorithm,
    required String holdTip,
    required String orientationTip,
    Color u0 = _g,
    Color u1 = _g,
    Color u2 = _g,
    Color u3 = _g,
    Color u5 = _g,
    Color u6 = _g,
    Color u7 = _g,
    Color u8 = _g,
    Color f0 = _g,
    Color f1 = _g,
    Color f2 = _g,
    Color f5 = _g,
    Color f8 = _g,
    Color r0 = _g,
    Color r1 = _g,
    Color r2 = _g,
    Color r3 = _g,
    Color r6 = _g,
  }) {
    final uGrid = <Color>[u0, u1, u2, u3, _y, u5, u6, u7, u8];
    final fRow0 = <Color>[f0, f1, f2];
    final fRow1 = <Color>[_gr, _gr, f5];
    final fRow2 = <Color>[_gr, _gr, f8];
    final rGrid = <Color>[
      r0, r1, r2,
      r3, _r, _r,
      r6, _r, _r,
    ];

    return CubePattern(
      id: id,
      name: name,
      subtitle: group,
      step: PatternStep.secondLayer,
      is3dF2l: true,
      f2lGroup: group,
      altAlgorithm: altAlgorithm,
      topGrid: uGrid,
      topStrip: fRow0,
      bottomStrip: fRow1,
      leftStrip: fRow2,
      rightGrid: rGrid,
      moves: moves,
      holdTip: holdTip,
      topLabel: 'Yellow (White on Bottom)',
      frontLabel: 'Target Slot at Front-Right',
      orientationTip: orientationTip,
      topFaceColor: _y,
      frontFaceColor: _gr,
      swapHint: 'Solves the Front-Right F2L corner + edge pair',
    );
  }

  static List<CubePattern> byGroup(String group) {
    if (group == 'All') return allCases;
    return allCases.where((c) => c.f2lGroup == group).toList();
  }

  static final List<CubePattern> allCases = [
    // =========================================================================
    // BASIC INSERTS (4)
    // =========================================================================
    _f2l(
      id: 'f2l_basic_1',
      name: 'Basic Insert 1',
      group: 'Basic Inserts',
      moves: ['U', 'R', "U'", "R'"],
      holdTip: 'White on bottom, target slot at Front-Right. Corner is at UFR with White facing Front.',
      orientationTip: 'White faces Front • Edge at Back',
      u8: _gr, f2: _w, r0: _r, u1: _r,
    ),
    _f2l(
      id: 'f2l_basic_2',
      name: 'Basic Insert 2',
      group: 'Basic Inserts',
      moves: ["y'", "U'", "R'", 'U', 'R'],
      altAlgorithm: "y U' (L' U L)",
      holdTip: 'Corner is at UFR with White facing Right; edge is at Left.',
      orientationTip: 'White faces Right • Edge at Left',
      u8: _r, f2: _gr, r0: _w, u3: _gr,
    ),
    _f2l(
      id: 'f2l_basic_3',
      name: 'Basic Insert 3',
      group: 'Basic Inserts',
      moves: ["y'", "R'", "U'", 'R'],
      altAlgorithm: "y (L' U' L)",
      holdTip: 'Connected pair at Back-Right/Front. Rotate y\' and insert into Front-Right.',
      orientationTip: 'Pre-paired • 3-move insert',
      u2: _r, r2: _w, u7: _gr, f1: _r,
    ),
    _f2l(
      id: 'f2l_basic_4',
      name: 'Basic Insert 4',
      group: 'Basic Inserts',
      moves: ['R', 'U', "R'"],
      holdTip: 'Connected pair ready on the Right. Simple 3-move R U R\' insert.',
      orientationTip: 'Pre-paired • R U R\'',
      u6: _gr, f0: _w, u5: _r, r1: _gr,
    ),

    // =========================================================================
    // F2L CASE 1 (6)
    // =========================================================================
    _f2l(
      id: 'f2l_c1_1',
      name: 'Case 1A (White Front, Edge Front)',
      group: 'F2L Case 1',
      moves: ["U'", 'R', "U'", "R'", 'U', "y'", "R'", "U'", 'R'],
      altAlgorithm: "y' U (R' U' R U') (R' U' R)",
      holdTip: 'Corner at UFR (White Front), edge at UF with matching colors on top.',
      orientationTip: 'Set up pair, then y\' insert',
      u8: _gr, f2: _w, r0: _r, u7: _gr, f1: _r,
    ),
    _f2l(
      id: 'f2l_c1_2',
      name: 'Case 1B (White Right, Edge Right)',
      group: 'F2L Case 1',
      moves: ["U'", 'R', 'U', "R'", 'U', 'R', 'U', "R'"],
      holdTip: 'Corner at UFR (White Right), edge at UR.',
      orientationTip: 'Hide corner, pair, insert',
      u8: _r, f2: _gr, r0: _w, u5: _r, r1: _gr,
    ),
    _f2l(
      id: 'f2l_c1_3',
      name: 'Case 1C (White Front, Edge Left)',
      group: 'F2L Case 1',
      moves: ["U'", 'R', 'U2', "R'", 'U', "y'", "R'", "U'", 'R'],
      altAlgorithm: "U' (R U2' R') d (R' U' R)",
      holdTip: 'Corner at UFR (White Front), edge at UL.',
      orientationTip: 'U\' R U2 R\' setup',
      u8: _gr, f2: _w, r0: _r, u3: _gr,
    ),
    _f2l(
      id: 'f2l_c1_4',
      name: 'Case 1D (White Right, Edge Back)',
      group: 'F2L Case 1',
      moves: ["R'", 'U2', 'R2', 'U', 'R2', 'U', 'R'],
      altAlgorithm: "y' U (R' U2 R) U' y (R U R')",
      holdTip: 'Rotationless 2-gen solution using R and U only.',
      orientationTip: 'Rotationless R/U trick',
      u8: _r, f2: _gr, r0: _w, u1: _r,
    ),
    _f2l(
      id: 'f2l_c1_5',
      name: 'Case 1E (White Front, Edge Right)',
      group: 'F2L Case 1',
      moves: ["y'", 'U', "R'", 'U', 'R', "U'", "R'", "U'", 'R'],
      altAlgorithm: "(R U' R' U) (R U' R') U2 (R U' R')",
      holdTip: 'Corner at UFR (White Front), edge at UR.',
      orientationTip: 'Rotate y\' and pair on right',
      u8: _gr, f2: _w, r0: _r, u5: _gr, r1: _r,
    ),
    _f2l(
      id: 'f2l_c1_6',
      name: 'Case 1F (White Right, Edge Front)',
      group: 'F2L Case 1',
      moves: ["U'", 'R', "U'", "R'", 'U', 'R', 'U', "R'"],
      holdTip: 'Corner at UFR (White Right), edge at UF.',
      orientationTip: 'Fast 2-gen R/U pair',
      u8: _r, f2: _gr, r0: _w, u7: _r, f1: _gr,
    ),

    // =========================================================================
    // F2L CASE 2 (4)
    // =========================================================================
    _f2l(
      id: 'f2l_c2_1',
      name: 'Case 2A (White Up, Edge Front)',
      group: 'F2L Case 2',
      moves: ["U'", 'R', 'U', "R'", 'U2', 'R', "U'", "R'"],
      holdTip: 'Corner at UFR with White facing UP; edge at UF.',
      orientationTip: 'White Up • Edge at Front',
      u8: _w, f2: _r, r0: _gr, u7: _gr, f1: _r,
    ),
    _f2l(
      id: 'f2l_c2_2',
      name: 'Case 2B (White Up, Edge Right)',
      group: 'F2L Case 2',
      moves: ["y'", 'U', "R'", "U'", 'R', 'U2', "R'", 'U', 'R'],
      altAlgorithm: "d (R' U' R) U2' (R' U R)",
      holdTip: 'Corner at UFR with White facing UP; edge at UR.',
      orientationTip: 'White Up • Edge at Right',
      u8: _w, f2: _r, r0: _gr, u5: _r, r1: _gr,
    ),
    _f2l(
      id: 'f2l_c2_3',
      name: 'Case 2C (White Up, Edge Left)',
      group: 'F2L Case 2',
      moves: ["U'", 'R', 'U2', "R'", 'U2', 'R', "U'", "R'"],
      holdTip: 'Corner at UFR (White Up), edge at UL.',
      orientationTip: 'White Up • Edge at Left',
      u8: _w, f2: _r, r0: _gr, u3: _gr,
    ),
    _f2l(
      id: 'f2l_c2_4',
      name: 'Case 2D (White Up, Edge Back)',
      group: 'F2L Case 2',
      moves: ["y'", 'U', "R'", 'U2', 'R', 'U2', "R'", 'U', 'R'],
      altAlgorithm: "d (R' U2 R) U2' (R' U R)",
      holdTip: 'Corner at UFR (White Up), edge at UB.',
      orientationTip: 'White Up • Edge at Back',
      u8: _w, f2: _r, r0: _gr, u1: _r,
    ),

    // =========================================================================
    // F2L CASE 3 (4)
    // =========================================================================
    _f2l(
      id: 'f2l_c3_1',
      name: 'Case 3A (White Up, Edge Right)',
      group: 'F2L Case 3',
      moves: ['U', 'R', 'U2', "R'", 'U', 'R', "U'", "R'"],
      holdTip: 'Corner at UFR (White Up), edge at UR matching front color.',
      orientationTip: 'White Up • U R U2 R\'',
      u8: _w, f2: _gr, r0: _r, u5: _gr, r1: _r,
    ),
    _f2l(
      id: 'f2l_c3_2',
      name: 'Case 3B (White Up, Edge Front)',
      group: 'F2L Case 3',
      moves: ["y'", "U'", "R'", 'U2', 'R', "U'", "R'", 'U', 'R'],
      holdTip: 'Corner at UFR (White Up), edge at UF matching right color.',
      orientationTip: 'White Up • y\' U\' R\' U2 R',
      u8: _w, f2: _gr, r0: _r, u7: _r, f1: _gr,
    ),
    _f2l(
      id: 'f2l_c3_3',
      name: 'Case 3C (White Up, Edge Back)',
      group: 'F2L Case 3',
      moves: ['U2', 'R', 'U', "R'", 'U', 'R', "U'", "R'"],
      altAlgorithm: "(R U' R') U2 (R U R')",
      holdTip: 'Corner at UFR (White Up), edge at UB.',
      orientationTip: 'White Up • U2 R U R\'',
      u8: _w, f2: _gr, r0: _r, u1: _gr,
    ),
    _f2l(
      id: 'f2l_c3_4',
      name: 'Case 3D (White Up, Edge Left)',
      group: 'F2L Case 3',
      moves: ["y'", 'U2', "R'", "U'", 'R', "U'", "R'", 'U', 'R'],
      altAlgorithm: "F' L' U2 L F",
      holdTip: 'Corner at UFR (White Up), edge at UL.',
      orientationTip: 'White Up • y\' U2 R\' U\' R',
      u8: _w, f2: _gr, r0: _r, u3: _r,
    ),

    // =========================================================================
    // INCORRECTLY CONNECTED PIECES (6)
    // =========================================================================
    _f2l(
      id: 'f2l_ic_1',
      name: 'Connected Wrong 1',
      group: 'Incorrectly Connected',
      moves: ["y'", "R'", 'U', 'R', 'U2', 'y', 'R', 'U', "R'"],
      altAlgorithm: "(R U R') U2 (R U' R' U) (R U' R')",
      holdTip: 'Corner and edge are touching in U layer but misaligned.',
      orientationTip: 'Split pair & re-insert',
      u8: _r, f2: _gr, r0: _w, u7: _gr, f1: _r,
    ),
    _f2l(
      id: 'f2l_ic_2',
      name: 'Connected Wrong 2',
      group: 'Incorrectly Connected',
      moves: ['R', "U'", "R'", 'U2', "y'", "R'", "U'", 'R'],
      altAlgorithm: "U F (R U R' U') F' (U R U' R')",
      holdTip: 'Pair is connected backwards at UFR/UR.',
      orientationTip: 'Separate & y\' insert',
      u8: _gr, f2: _w, r0: _r, u5: _r, r1: _gr,
    ),
    _f2l(
      id: 'f2l_ic_3',
      name: 'Connected Wrong 3',
      group: 'Incorrectly Connected',
      moves: ['R', 'U2', "R'", "U'", 'R', 'U', "R'"],
      holdTip: 'Fast 7-move R/U solution when pair is mis-connected at UFR/UR.',
      orientationTip: '7-move 2-gen split',
      u8: _r, f2: _gr, r0: _w, u5: _gr, r1: _r,
    ),
    _f2l(
      id: 'f2l_ic_4',
      name: 'Connected Wrong 4',
      group: 'Incorrectly Connected',
      moves: ["y'", "R'", 'U2', 'R', 'U', "R'", "U'", 'R'],
      holdTip: 'Mirror of Connected Wrong 3 from the right-back angle.',
      orientationTip: 'y\' 7-move split',
      u8: _gr, f2: _w, r0: _r, u7: _r, f1: _gr,
    ),
    _f2l(
      id: 'f2l_ic_5',
      name: 'Connected Wrong 5',
      group: 'Incorrectly Connected',
      moves: ['U', 'R', "U'", "R'", "U'", 'R', "U'", "R'", 'U', 'R', "U'", "R'"],
      altAlgorithm: "(R U R' U2') (R U R' U') (R U R')",
      holdTip: 'White faces Up while edge is attached next to it.',
      orientationTip: 'Split then R U\' R\'',
      u8: _w, f2: _r, r0: _gr, u5: _gr, r1: _r,
    ),
    _f2l(
      id: 'f2l_ic_6',
      name: 'Connected Wrong 6',
      group: 'Incorrectly Connected',
      moves: ["y'", "U'", "R'", 'U', 'R', 'U', "R'", 'U', 'R', "U'", "R'", 'U', 'R'],
      altAlgorithm: "F (U R U' R') F' (R U' R')",
      holdTip: 'White faces Up with flipped edge attached at UF.',
      orientationTip: 'Mirror of Connected Wrong 5',
      u8: _w, f2: _gr, r0: _r, u7: _gr, f1: _r,
    ),

    // =========================================================================
    // CORNER IN PLACE, EDGE IN U FACE (6)
    // =========================================================================
    _f2l(
      id: 'f2l_cip_1',
      name: 'Corner Solved, Edge in U (Front)',
      group: 'Corner in Place',
      moves: ["U'", "F'", 'R', 'U', "R'", "U'", "R'", 'F', 'R'],
      altAlgorithm: "R' F' R U (R U' R') F",
      holdTip: 'Corner is already solved at bottom Front-Right; edge is in U.',
      orientationTip: 'Corner at DFR • Edge at UF',
      f8: _gr, r6: _r, u7: _r, f1: _gr,
    ),
    _f2l(
      id: 'f2l_cip_2',
      name: 'Corner Solved, Edge in U (Right)',
      group: 'Corner in Place',
      moves: ['U', 'R', "U'", "R'", "U'", "F'", 'U', 'F'],
      altAlgorithm: "U (R U' R') (F R' F' R)",
      holdTip: 'Corner is already solved at bottom Front-Right; edge is at UR.',
      orientationTip: 'Corner at DFR • Edge at UR',
      f8: _gr, r6: _r, u5: _gr, r1: _r,
    ),
    _f2l(
      id: 'f2l_cip_3',
      name: 'Corner Twisted (White Front) 1',
      group: 'Corner in Place',
      moves: ['R', "U'", "R'", 'U', 'R', "U'", "R'"],
      holdTip: 'Corner is in bottom slot with White facing Front; edge is at UR.',
      orientationTip: 'White Front in slot',
      f8: _w, r6: _gr, u5: _r, r1: _gr,
    ),
    _f2l(
      id: 'f2l_cip_4',
      name: 'Corner Twisted (White Right) 1',
      group: 'Corner in Place',
      moves: ["y'", "R'", 'U', 'R', "U'", "R'", 'U', 'R'],
      holdTip: 'Corner is in bottom slot with White facing Right; edge is at UF.',
      orientationTip: 'White Right in slot',
      f8: _r, r6: _w, u7: _gr, f1: _r,
    ),
    _f2l(
      id: 'f2l_cip_5',
      name: 'Corner Twisted (White Right) 2',
      group: 'Corner in Place',
      moves: ["y'", "R'", "U'", 'R', 'U', "R'", "U'", 'R'],
      altAlgorithm: "(R' F R F') U (R U' R')",
      holdTip: 'Corner at DFR (White Right); edge at UR.',
      orientationTip: 'White Right • Edge at UR',
      f8: _r, r6: _w, u5: _gr, r1: _r,
    ),
    _f2l(
      id: 'f2l_cip_6',
      name: 'Corner Twisted (White Front) 2',
      group: 'Corner in Place',
      moves: ['R', 'U', "R'", "U'", 'R', 'U', "R'"],
      holdTip: 'Corner at DFR (White Front); edge at UF.',
      orientationTip: 'White Front • Sexy Move',
      f8: _w, r6: _gr, u7: _r, f1: _gr,
    ),

    // =========================================================================
    // EDGE IN PLACE, CORNER IN U FACE (6)
    // =========================================================================
    _f2l(
      id: 'f2l_eip_1',
      name: 'Edge Solved, Corner White Up',
      group: 'Edge in Place',
      moves: ['R', "U'", "R'", 'U', "y'", "R'", 'U', 'R'],
      altAlgorithm: "U' (R' F R F') (R U' R')",
      holdTip: 'Edge is solved at FR; corner is at UFR with White facing Up.',
      orientationTip: 'Edge at FR • White Up',
      f5: _gr, r3: _r, u8: _w, f2: _gr, r0: _r,
    ),
    _f2l(
      id: 'f2l_eip_2',
      name: 'Edge Flipped, Corner White Up',
      group: 'Edge in Place',
      moves: ['U', 'R', "U'", "R'", 'U', 'R', "U'", "R'", 'U', 'R', "U'", "R'"],
      holdTip: 'Edge is flipped at FR; corner at UFR with White Up.',
      orientationTip: 'Flipped Edge • White Up',
      f5: _r, r3: _gr, u8: _w, f2: _gr, r0: _r,
    ),
    _f2l(
      id: 'f2l_eip_3',
      name: 'Edge Solved, Corner White Front',
      group: 'Edge in Place',
      moves: ["U'", 'R', "U'", "R'", 'U2', 'R', "U'", "R'"],
      holdTip: 'Edge solved at FR; corner at UFR with White facing Front.',
      orientationTip: 'Edge at FR • White Front',
      f5: _gr, r3: _r, u8: _gr, f2: _w, r0: _r,
    ),
    _f2l(
      id: 'f2l_eip_4',
      name: 'Edge Solved, Corner White Right',
      group: 'Edge in Place',
      moves: ['U', 'R', 'U', "R'", 'U2', 'R', 'U', "R'"],
      holdTip: 'Edge solved at FR; corner at UFR with White facing Right.',
      orientationTip: 'Edge at FR • White Right',
      f5: _gr, r3: _r, u8: _r, f2: _gr, r0: _w,
    ),
    _f2l(
      id: 'f2l_eip_5',
      name: 'Edge Flipped, Corner White Right',
      group: 'Edge in Place',
      moves: ["U'", 'R', 'U', "R'", 'U', "y'", "R'", "U'", 'R'],
      holdTip: 'Edge flipped at FR; corner at UFR with White facing Right.',
      orientationTip: 'Flipped Edge • White Right',
      f5: _r, r3: _gr, u8: _r, f2: _gr, r0: _w,
    ),
    _f2l(
      id: 'f2l_eip_6',
      name: 'Edge Flipped, Corner White Front',
      group: 'Edge in Place',
      moves: ['U', "F'", "U'", 'F', "U'", 'R', 'U', "R'"],
      holdTip: 'Edge flipped at FR; corner at UFR with White facing Front.',
      orientationTip: 'Flipped Edge • White Front',
      f5: _r, r3: _gr, u8: _gr, f2: _w, r0: _r,
    ),

    // =========================================================================
    // EDGE AND CORNER IN PLACE (5)
    // =========================================================================
    _f2l(
      id: 'f2l_bip_1',
      name: 'Both in Place: Edge Flipped',
      group: 'Both in Place',
      moves: ['R', "U'", "R'", 'd', "R'", 'U2', 'R', 'U2', "R'", 'U', 'R'],
      holdTip: 'Corner is solved at DFR, but the middle edge at FR is flipped.',
      orientationTip: 'Corner Solved • Edge Flipped',
      f5: _r, r3: _gr, f8: _gr, r6: _r,
    ),
    _f2l(
      id: 'f2l_bip_2',
      name: 'Both in Place: Corner Twisted (Front)',
      group: 'Both in Place',
      moves: ['R', "U'", "R'", "U'", 'R', 'U', "R'", 'U2', 'R', "U'", "R'"],
      altAlgorithm: "(R U R' U') R U2 R' U' (R U R')",
      holdTip: 'Edge is solved at FR, but corner at DFR is twisted (White Front).',
      orientationTip: 'Edge Solved • White Front',
      f5: _gr, r3: _r, f8: _w, r6: _gr,
    ),
    _f2l(
      id: 'f2l_bip_3',
      name: 'Both in Place: Corner Twisted (Right)',
      group: 'Both in Place',
      moves: ['R', "U'", "R'", 'U', 'R', 'U2', "R'", 'U', 'R', "U'", "R'"],
      altAlgorithm: "(R U R') U2' (R U' R' U) (R U R')",
      holdTip: 'Edge is solved at FR, but corner at DFR is twisted (White Right).',
      orientationTip: 'Edge Solved • White Right',
      f5: _gr, r3: _r, f8: _r, r6: _w,
    ),
    _f2l(
      id: 'f2l_bip_4',
      name: 'Both in Place: Both Twisted 1',
      group: 'Both in Place',
      moves: ["F'", 'U', 'F', 'U2', 'R', 'U', "R'", 'U', 'R', "U'", "R'"],
      altAlgorithm: "(R U' R') F (R U R' U') F' (R U' R')",
      holdTip: 'Both corner and edge are in the FR slot, both oriented wrong.',
      orientationTip: 'Edge Flipped • White Front',
      f5: _r, r3: _gr, f8: _w, r6: _gr,
    ),
    _f2l(
      id: 'f2l_bip_5',
      name: 'Both in Place: Both Twisted 2',
      group: 'Both in Place',
      moves: ['R', 'U', "R'", "U'", 'R', "U'", "R'", 'U2', "y'", "R'", "U'", 'R'],
      holdTip: 'Both corner and edge are in the FR slot (White Right, edge flipped).',
      orientationTip: 'Edge Flipped • White Right',
      f5: _r, r3: _gr, f8: _r, r6: _w,
    ),
  ];
}
