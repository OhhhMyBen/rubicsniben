import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'cube_move.dart';

/// 54-sticker state model for a 3x3 Rubik's Cube.
/// Faces are indexed 0..8 row-major per face: U, D, L, R, F, B.
class CubeState {
  final Map<CubeFace, List<CubeFace>> stickers;

  CubeState._(this.stickers);

  factory CubeState.solved() {
    return CubeState._({
      for (final f in CubeFace.values) f: List<CubeFace>.filled(9, f),
    });
  }

  CubeState copy() {
    return CubeState._({
      for (final entry in stickers.entries)
        entry.key: List<CubeFace>.from(entry.value),
    });
  }

  bool get isSolved {
    for (final face in CubeFace.values) {
      final list = stickers[face]!;
      if (list.any((s) => s != face)) return false;
    }
    return true;
  }

  /// Validates that each of the 6 colors appears exactly 9 times
  /// and that center stickers match their respective faces.
  String? validate() {
    final counts = <CubeFace, int>{for (final f in CubeFace.values) f: 0};
    for (final face in CubeFace.values) {
      final list = stickers[face]!;
      if (list[4] != face) {
        return 'Center sticker on ${face.name.toUpperCase()} must match its face color.';
      }
      for (final s in list) {
        counts[s] = (counts[s] ?? 0) + 1;
      }
    }
    for (final entry in counts.entries) {
      if (entry.value != 9) {
        return 'Color ${entry.key.name.toUpperCase()} appears ${entry.value} times (expected 9).';
      }
    }
    return null;
  }

  static Color colorForFace(CubeFace face) {
    return switch (face) {
      CubeFace.u => AppTheme.cubeWhite,
      CubeFace.d => AppTheme.cubeYellow,
      CubeFace.r => AppTheme.cubeRed,
      CubeFace.l => AppTheme.cubeOrange,
      CubeFace.f => AppTheme.cubeGreen,
      CubeFace.b => AppTheme.cubeBlue,
    };
  }

  /// Applies a single Singmaster move to the 54-sticker state.
  void applyMove(CubeMove move) {
    final turns = move.quarterTurns == 2 ? 2 : (move.quarterTurns == -1 ? 3 : 1);
    for (int i = 0; i < turns; i++) {
      _rotateQuarterCW(move.face);
    }
  }

  void _rotateFaceCW(CubeFace face) {
    final f = stickers[face]!;
    stickers[face] = [
      f[6], f[3], f[0],
      f[7], f[4], f[1],
      f[8], f[5], f[2],
    ];
  }

  void _rotateQuarterCW(CubeFace face) {
    _rotateFaceCW(face);
    final u = stickers[CubeFace.u]!;
    final d = stickers[CubeFace.d]!;
    final l = stickers[CubeFace.l]!;
    final r = stickers[CubeFace.r]!;
    final f = stickers[CubeFace.f]!;
    final b = stickers[CubeFace.b]!;

    switch (face) {
      case CubeFace.u:
        final temp = [f[0], f[1], f[2]];
        f[0] = r[0]; f[1] = r[1]; f[2] = r[2];
        r[0] = b[0]; r[1] = b[1]; r[2] = b[2];
        b[0] = l[0]; b[1] = l[1]; b[2] = l[2];
        l[0] = temp[0]; l[1] = temp[1]; l[2] = temp[2];
      case CubeFace.d:
        final temp = [f[6], f[7], f[8]];
        f[6] = l[6]; f[7] = l[7]; f[8] = l[8];
        l[6] = b[6]; l[7] = b[7]; l[8] = b[8];
        b[6] = r[6]; b[7] = r[7]; b[8] = r[8];
        r[6] = temp[0]; r[7] = temp[1]; r[8] = temp[2];
      case CubeFace.r:
        final temp = [u[2], u[5], u[8]];
        u[2] = f[2]; u[5] = f[5]; u[8] = f[8];
        f[2] = d[2]; f[5] = d[5]; f[8] = d[8];
        d[2] = b[6]; d[5] = b[3]; d[8] = b[0];
        b[6] = temp[0]; b[3] = temp[1]; b[0] = temp[2];
      case CubeFace.l:
        final temp = [u[0], u[3], u[6]];
        u[0] = b[8]; u[3] = b[5]; u[6] = b[2];
        b[8] = d[0]; b[5] = d[3]; b[2] = d[6];
        d[0] = f[0]; d[3] = f[3]; d[6] = f[6];
        f[0] = temp[0]; f[3] = temp[1]; f[6] = temp[2];
      case CubeFace.f:
        final temp = [u[6], u[7], u[8]];
        u[6] = l[8]; u[7] = l[5]; u[8] = l[2];
        l[8] = d[2]; l[5] = d[1]; l[2] = d[0];
        d[2] = r[0]; d[1] = r[3]; d[0] = r[6];
        r[0] = temp[0]; r[3] = temp[1]; r[6] = temp[2];
      case CubeFace.b:
        final temp = [u[0], u[1], u[2]];
        u[0] = r[2]; u[1] = r[5]; u[2] = r[8];
        r[2] = d[8]; r[5] = d[7]; r[8] = d[6];
        d[8] = l[6]; d[7] = l[3]; d[6] = l[0];
        l[6] = temp[0]; l[3] = temp[1]; l[0] = temp[2];
    }
  }

  /// Generates a valid 20-move random scramble without redundant consecutive faces.
  static List<CubeMove> generateScramble({int length = 20}) {
    final rng = Random();
    final moves = <CubeMove>[];
    CubeFace? lastFace;
    const turns = [1, -1, 2];

    for (int i = 0; i < length; i++) {
      CubeFace face;
      do {
        face = CubeFace.values[rng.nextInt(CubeFace.values.length)];
      } while (face == lastFace);
      lastFace = face;
      moves.add(CubeMove(
        face: face,
        quarterTurns: turns[rng.nextInt(turns.length)],
        stage: 'Scramble',
      ));
    }
    return moves;
  }
}
