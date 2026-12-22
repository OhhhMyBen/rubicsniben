import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';

/// Isometric 3D Rubik's Cube widget showing Top (U), Front (F), and Right (R)
/// faces together — matching the CubeSkills VisualCube F2L style.
class F2lCube3dWidget extends StatelessWidget {
  final CubePattern pattern;
  final AppSettings? settings;
  final double size;

  const F2lCube3dWidget({
    super.key,
    required this.pattern,
    this.settings,
    this.size = 116,
  });

  Color _resolveColor(BuildContext context, Color raw) {
    if (raw == AppTheme.stickerUnsolved) {
      return AppTheme.unsolvedOf(context);
    }
    return settings?.mapStickerColor(raw) ?? raw;
  }

  @override
  Widget build(BuildContext context) {
    // Isometric projection constants: cos(30°) and sin(30°)
    const a = 0.8660254;
    const b = 0.5;

    final faceSize = size * 0.48;
    final totalW = faceSize * 2 * a;
    final totalH = faceSize * 2;
    final cx = totalW / 2;
    final cy = faceSize * b;

    // Matrix for Top (U) face: (u, v) -> (cx + (u-v)*a, cy - faceSize*b + (u+v)*b)
    final topMatrix = Matrix4.identity()
      ..setEntry(0, 0, a)
      ..setEntry(1, 0, b)
      ..setEntry(0, 1, -a)
      ..setEntry(1, 1, b)
      ..setEntry(0, 3, cx)
      ..setEntry(1, 3, cy - faceSize * b);

    // Matrix for Front (F) face: (u, v) -> (cx - faceSize*a + u*a, cy + u*b + v)
    final frontMatrix = Matrix4.identity()
      ..setEntry(0, 0, a)
      ..setEntry(1, 0, b)
      ..setEntry(0, 1, 0.0)
      ..setEntry(1, 1, 1.0)
      ..setEntry(0, 3, cx - faceSize * a)
      ..setEntry(1, 3, cy);

    // Matrix for Right (R) face: (u, v) -> (cx + u*a, cy + faceSize*b - u*b + v)
    final rightMatrix = Matrix4.identity()
      ..setEntry(0, 0, a)
      ..setEntry(1, 0, -b)
      ..setEntry(0, 1, 0.0)
      ..setEntry(1, 1, 1.0)
      ..setEntry(0, 3, cx)
      ..setEntry(1, 3, cy + faceSize * b);

    // topGrid = U face, topStrip holds F face? Wait: for F2L we store:
    // topGrid = U face (9), bottomStrip/leftStrip/rightStrip unused or:
    // topGrid = U face (9), frontGrid = bottomStrip(3)+... -> Let's check:
    // In CubePattern:
    // - topGrid (9) = U face
    // - bottomStrip (9? No, we can pass frontGrid via topStrip+bottomStrip+leftStrip or just add frontGrid!
    // Wait: let's check what CubePattern has: topGrid (U, 9), rightGrid (R, 9), and we can store F (9) in topStrip+bottomStrip+leftStrip OR add frontGrid!
    // Actually, let's check: in CubePattern, we used topStrip (3), bottomStrip (3), leftStrip (3) = 9! Even cleaner: let's use topStrip + bottomStrip + leftStrip OR add frontGrid?
    // Let's check: we can read `frontGrid` from `pattern.topStrip + pattern.bottomStrip + pattern.leftStrip` if length == 9, OR let's just add `frontGrid`? Let's keep it super clean and readable by using `topStrip + bottomStrip + leftStrip`? No, adding `frontGrid` or using a helper is way clearer. Let's check `pattern.rightGrid`!
    final uColors = pattern.topGrid;
    final fColors = [
      ...pattern.topStrip,
      ...pattern.bottomStrip,
      ...pattern.leftStrip,
    ];
    final rColors = pattern.rightGrid;

    return SizedBox(
      width: math.max(totalW, size * 0.85),
      height: totalH,
      child: Center(
        child: SizedBox(
          width: totalW,
          height: totalH,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Transform(
                transform: topMatrix,
                alignment: Alignment.topLeft,
                child: _IsometricFaceGrid(
                  size: faceSize,
                  colors: uColors.map((c) => _resolveColor(context, c)).toList(),
                ),
              ),
              Transform(
                transform: frontMatrix,
                alignment: Alignment.topLeft,
                child: _IsometricFaceGrid(
                  size: faceSize,
                  colors: fColors.map((c) => _resolveColor(context, c)).toList(),
                ),
              ),
              Transform(
                transform: rightMatrix,
                alignment: Alignment.topLeft,
                child: _IsometricFaceGrid(
                  size: faceSize,
                  colors: rColors.map((c) => _resolveColor(context, c)).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IsometricFaceGrid extends StatelessWidget {
  final double size;
  final List<Color> colors;

  const _IsometricFaceGrid({
    required this.size,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final cellGap = (size * 0.045).clamp(1.2, 2.8);
    final cellSize = (size - cellGap * 4) / 3;
    final radius = (cellSize * 0.16).clamp(1.5, 4.0);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(cellGap),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0D13),
        border: Border.all(
          color: const Color(0xFF0B0D13),
          width: 0.8,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(3, (row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(3, (col) {
              final idx = row * 3 + col;
              final color =
                  idx < colors.length ? colors[idx] : AppTheme.stickerUnsolved;
              return Container(
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(radius),
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}
