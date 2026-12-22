import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'cube_pattern.dart';

/// 54-sticker 3x3 cube simulator for animating sample moves step by step.
class CubeSimulator {
  late List<Color> u;
  late List<Color> d;
  late List<Color> f;
  late List<Color> b;
  late List<Color> l;
  late List<Color> r;

  CubeSimulator.fromPattern(CubePattern pattern) {
    const gr = AppTheme.stickerGreen;
    const rd = AppTheme.stickerRed;
    const or = AppTheme.stickerOrange;
    const bl = AppTheme.stickerBlue;
    const wh = AppTheme.stickerWhite;
    const ye = AppTheme.stickerYellow;

    if (pattern.is3dF2l) {
      u = List<Color>.from(pattern.topGrid);
      f = [
        ...pattern.topStrip,
        ...pattern.bottomStrip,
        ...pattern.leftStrip,
      ];
      r = List<Color>.from(pattern.rightGrid);
      l = List<Color>.filled(9, or);
      b = List<Color>.filled(9, bl);
      d = List<Color>.filled(9, wh);
      return;
    }

    if (pattern.isFrontView) {
      final isStep2 = pattern.step == PatternStep.secondLayer;
      u = <Color>[
        AppTheme.stickerUnsolved, AppTheme.stickerUnsolved, AppTheme.stickerUnsolved,
        AppTheme.stickerUnsolved, pattern.topFaceColor, AppTheme.stickerUnsolved,
        ...pattern.topStrip,
      ];
      f = List<Color>.from(pattern.topGrid);
      r = <Color>[
        AppTheme.stickerUnsolved, AppTheme.stickerUnsolved, AppTheme.stickerUnsolved,
        AppTheme.stickerUnsolved, rd, isStep2 ? rd : AppTheme.stickerUnsolved,
        AppTheme.stickerUnsolved, isStep2 ? rd : AppTheme.stickerUnsolved,
        isStep2 ? rd : AppTheme.stickerUnsolved,
      ];
      l = List<Color>.filled(9, or);
      b = List<Color>.filled(9, bl);
      d = List<Color>.filled(9, wh);
      return;
    }

    // Step 3 (OLL) & Step 4 (PLL)
    u = List<Color>.from(pattern.topGrid);
    f = [
      ...pattern.bottomStrip,
      gr, gr, gr,
      gr, gr, gr,
    ];
    final rightTop = pattern.rightStrip.length == 3
        ? pattern.rightStrip.reversed.toList()
        : List<Color>.filled(3, AppTheme.stickerUnsolved);
    r = [
      ...rightTop,
      rd, rd, rd,
      rd, rd, rd,
    ];
    final leftTop = pattern.leftStrip.length == 3
        ? pattern.leftStrip
        : List<Color>.filled(3, AppTheme.stickerUnsolved);
    l = [
      ...leftTop,
      or, or, or,
      or, or, or,
    ];
    final backTop = pattern.topStrip.length == 3
        ? pattern.topStrip.reversed.toList()
        : List<Color>.filled(3, AppTheme.stickerUnsolved);
    b = [
      ...backTop,
      bl, bl, bl,
      bl, bl, bl,
    ];
    d = List<Color>.filled(9, ye == pattern.topFaceColor ? wh : ye);
  }

  void applyMoves(List<String> moves) {
    for (final m in moves) {
      applyMove(m);
    }
  }

  void applyMove(String move) {
    if (move.isEmpty) return;
    final base = move[0];
    final mod = move.length > 1 ? move.substring(1) : '';
    final times = mod == '2' ? 2 : (mod == "'" ? 3 : 1);
    for (var i = 0; i < times; i++) {
      _applyBaseCw(base);
    }
  }

  void _applyBaseCw(String base) {
    switch (base) {
      case 'U':
        _rotCw(u);
        _cycle4(f, [0, 1, 2], l, [0, 1, 2], b, [0, 1, 2], r, [0, 1, 2]);
      case 'D':
        _rotCw(d);
        _cycle4(f, [6, 7, 8], r, [6, 7, 8], b, [6, 7, 8], l, [6, 7, 8]);
      case 'R':
        _rotCw(r);
        _cycle4(u, [2, 5, 8], b, [6, 3, 0], d, [2, 5, 8], f, [2, 5, 8]);
      case 'L':
        _rotCw(l);
        _cycle4(u, [0, 3, 6], f, [0, 3, 6], d, [0, 3, 6], b, [8, 5, 2]);
      case 'F':
        _rotCw(f);
        _cycle4(u, [6, 7, 8], r, [0, 3, 6], d, [2, 1, 0], l, [8, 5, 2]);
      case 'B':
        _rotCw(b);
        _cycle4(u, [2, 1, 0], l, [0, 3, 6], d, [6, 7, 8], r, [8, 5, 2]);
      case 'M':
        // M follows L (top -> front -> bottom -> back)
        _cycle4(u, [1, 4, 7], f, [1, 4, 7], d, [1, 4, 7], b, [7, 4, 1]);
      case 'r':
        _applyBaseCw('R');
        for (var i = 0; i < 3; i++) {
          _applyBaseCw('M'); // M' = 3x M
        }
      case 'f':
        _applyBaseCw('z');
        _applyBaseCw('B');
      case 'u':
        _applyBaseCw('y');
        _applyBaseCw('D');
      case 'd':
        for (var i = 0; i < 3; i++) {
          _applyBaseCw('y'); // y'
        }
        _applyBaseCw('U');
      case 'x':
        // Whole cube like R
        _applyBaseCw('R');
        for (var i = 0; i < 3; i++) {
          _applyBaseCw('M');
          _applyBaseCw('L');
        }
      case 'y':
        // Whole cube like U
        _rotCw(u);
        for (var i = 0; i < 3; i++) {
          _rotCw(d);
        }
        final oldF = f;
        f = r;
        r = b;
        b = l;
        l = oldF;
      case 'z':
        // Whole cube like F
        _rotCw(f);
        for (var i = 0; i < 3; i++) {
          _rotCw(b);
        }
        final oldU = u;
        u = List<Color>.from(l);
        _rotCw(u);
        l = List<Color>.from(d);
        _rotCw(l);
        d = List<Color>.from(r);
        _rotCw(d);
        r = oldU;
        _rotCw(r);
    }
  }

  void _rotCw(List<Color> face) {
    final c = List<Color>.from(face);
    face[0] = c[6];
    face[1] = c[3];
    face[2] = c[0];
    face[3] = c[7];
    face[4] = c[4];
    face[5] = c[1];
    face[6] = c[8];
    face[7] = c[5];
    face[8] = c[2];
  }

  void _cycle4(
    List<Color> f1,
    List<int> i1,
    List<Color> f2,
    List<int> i2,
    List<Color> f3,
    List<int> i3,
    List<Color> f4,
    List<int> i4,
  ) {
    final tmp = [f4[i4[0]], f4[i4[1]], f4[i4[2]]];
    for (var k = 0; k < 3; k++) {
      f4[i4[k]] = f3[i3[k]];
      f3[i3[k]] = f2[i2[k]];
      f2[i2[k]] = f1[i1[k]];
      f1[i1[k]] = tmp[k];
    }
  }
}
