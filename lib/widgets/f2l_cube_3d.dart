import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';

/// Universal isometric 3D Rubik's Cube widget showing Top (U), Front (F), and
/// Right (R) faces simultaneously for all steps (1st Layer, 2nd Layer, F2L,
/// 3rd Layer OLL, and 3rd Layer PLL) including perspective swap arrows.
class Cube3dWidget extends StatelessWidget {
  final CubePattern pattern;
  final AppSettings? settings;
  final double size;
  final bool showSwapHint;

  const Cube3dWidget({
    super.key,
    required this.pattern,
    this.settings,
    this.size = 116,
    this.showSwapHint = false,
  });

  Color _resolveColor(BuildContext context, Color raw) {
    if (raw == AppTheme.stickerUnsolved) {
      return AppTheme.unsolvedOf(context);
    }
    return settings?.mapStickerColor(raw) ?? raw;
  }

  ({List<Color> u, List<Color> f, List<Color> r}) _extractFaces() {
    const uUn = AppTheme.stickerUnsolved;
    const gr = AppTheme.stickerGreen;
    const r = AppTheme.stickerRed;

    if (pattern.is3dF2l) {
      return (
        u: pattern.topGrid,
        f: [
          ...pattern.topStrip,
          ...pattern.bottomStrip,
          ...pattern.leftStrip,
        ],
        r: pattern.rightGrid,
      );
    }

    if (pattern.isFrontView) {
      // Step 1 & Step 2 front-facing patterns:
      // F = pattern.topGrid (9 stickers)
      // U = unsolved top stickers with topFaceColor center and topStrip on front row [6,7,8]
      // R = right center + solved bottom rows on Step 2
      final isStep2 = pattern.step == PatternStep.secondLayer;
      final u = <Color>[
        uUn, uUn, uUn,
        uUn, pattern.topFaceColor, uUn,
        ...pattern.topStrip,
      ];
      final rFace = <Color>[
        uUn, uUn, uUn,
        uUn, r, isStep2 ? r : uUn,
        uUn, isStep2 ? r : uUn, isStep2 ? r : uUn,
      ];
      return (u: u, f: pattern.topGrid, r: rFace);
    }

    // Step 3 (OLL) & Step 4 (PLL) top-layer patterns:
    // U = pattern.topGrid (9 stickers)
    // F = top row is pattern.bottomStrip (front-facing), bottom 2 rows solved Green
    // R = top row is pattern.rightStrip.reversed (front-right to back-right), bottom 2 rows solved Red
    final f = <Color>[
      ...pattern.bottomStrip,
      gr, gr, gr,
      gr, gr, gr,
    ];
    final rightTop = pattern.rightStrip.length == 3
        ? pattern.rightStrip.reversed.toList()
        : <Color>[uUn, uUn, uUn];
    final rFace = <Color>[
      ...rightTop,
      r, r, r,
      r, r, r,
    ];
    return (u: pattern.topGrid, f: f, r: rFace);
  }

  List<_Rendered3dArrow> _buildArrows(double faceSize) {
    final arrows = pattern.swapArrows;
    if (arrows.isEmpty) return const [];

    final cellGap = (faceSize * 0.045).clamp(1.2, 2.8);
    final cellSize = (faceSize - cellGap * 4) / 3;
    final handledPairs = <String>{};
    final result = <_Rendered3dArrow>[];

    Offset centerOf(int index) {
      final row = index ~/ 3;
      final col = index % 3;
      final x = cellGap + col * (cellSize + cellGap) + cellSize / 2;
      final y = cellGap + row * (cellSize + cellGap) + cellSize / 2;
      return Offset(x, y);
    }

    for (final arrow in arrows) {
      final forwardKey = '${arrow.from}->${arrow.to}';
      final reverseKey = '${arrow.to}->${arrow.from}';
      if (handledPairs.contains(forwardKey)) continue;

      final isMutual = arrows.any(
        (other) => other.from == arrow.to && other.to == arrow.from,
      );
      handledPairs.add(forwardKey);
      if (isMutual) {
        handledPairs.add(reverseKey);
      }

      final p1 = centerOf(arrow.from);
      final p2 = centerOf(arrow.to);
      final dx = p2.dx - p1.dx;
      final dy = p2.dy - p1.dy;
      final fullDist = math.sqrt(dx * dx + dy * dy);
      final trim = cellSize * 0.24;
      final length = (fullDist - trim).clamp(8.0, fullDist);
      final angle = math.atan2(dy, dx);
      final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);

      result.add(
        _Rendered3dArrow(
          midpoint: mid,
          length: length,
          angle: angle,
          isBidirectional: isMutual,
          thickness: (cellSize * 0.12).clamp(1.6, 3.0),
          headSize: (cellSize * 0.48).clamp(8.0, 15.0),
        ),
      );
    }
    return result;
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

    final topMatrix = Matrix4.identity()
      ..setEntry(0, 0, a)
      ..setEntry(1, 0, b)
      ..setEntry(0, 1, -a)
      ..setEntry(1, 1, b)
      ..setEntry(0, 3, cx)
      ..setEntry(1, 3, cy - faceSize * b);

    final frontMatrix = Matrix4.identity()
      ..setEntry(0, 0, a)
      ..setEntry(1, 0, b)
      ..setEntry(0, 1, 0.0)
      ..setEntry(1, 1, 1.0)
      ..setEntry(0, 3, cx - faceSize * a)
      ..setEntry(1, 3, cy);

    final rightMatrix = Matrix4.identity()
      ..setEntry(0, 0, a)
      ..setEntry(1, 0, -b)
      ..setEntry(0, 1, 0.0)
      ..setEntry(1, 1, 1.0)
      ..setEntry(0, 3, cx)
      ..setEntry(1, 3, cy + faceSize * b);

    final faces = _extractFaces();
    final arrows = _buildArrows(faceSize);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final hintColor = pattern.isFix ? AppTheme.warningAmber : AppTheme.accent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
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
                      colors: faces.u
                          .map((c) => _resolveColor(context, c))
                          .toList(),
                      arrows: arrows,
                    ),
                  ),
                  Transform(
                    transform: frontMatrix,
                    alignment: Alignment.topLeft,
                    child: _IsometricFaceGrid(
                      size: faceSize,
                      colors: faces.f
                          .map((c) => _resolveColor(context, c))
                          .toList(),
                    ),
                  ),
                  Transform(
                    transform: rightMatrix,
                    alignment: Alignment.topLeft,
                    child: _IsometricFaceGrid(
                      size: faceSize,
                      colors: faces.r
                          .map((c) => _resolveColor(context, c))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showSwapHint && pattern.swapHint != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: hintColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hintColor.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.swap_horiz_rounded,
                  size: 16,
                  color: hintColor,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    settings?.adaptColorText(pattern.swapHint!) ??
                        pattern.swapHint!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Rendered3dArrow {
  final Offset midpoint;
  final double length;
  final double angle;
  final bool isBidirectional;
  final double thickness;
  final double headSize;

  const _Rendered3dArrow({
    required this.midpoint,
    required this.length,
    required this.angle,
    required this.isBidirectional,
    required this.thickness,
    required this.headSize,
  });
}

class _IsometricFaceGrid extends StatelessWidget {
  final double size;
  final List<Color> colors;
  final List<_Rendered3dArrow> arrows;

  const _IsometricFaceGrid({
    required this.size,
    required this.colors,
    this.arrows = const [],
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
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(3, (row) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(3, (col) {
                  final idx = row * 3 + col;
                  final color = idx < colors.length
                      ? colors[idx]
                      : AppTheme.stickerUnsolved;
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
          ...arrows.map((a) {
            final boxHeight = a.headSize;
            return Positioned(
              left: a.midpoint.dx - cellGap - a.length / 2,
              top: a.midpoint.dy - cellGap - boxHeight / 2,
              width: a.length,
              height: boxHeight,
              child: Transform.rotate(
                angle: a.angle,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: a.length - (a.headSize * 0.55),
                      height: a.thickness,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F1117),
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.5),
                            blurRadius: 2,
                            spreadRadius: 0.4,
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: a.headSize,
                        color: const Color(0xFF0F1117),
                        shadows: [
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.55),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    if (a.isBidirectional)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Transform.rotate(
                          angle: math.pi,
                          child: Icon(
                            Icons.play_arrow_rounded,
                            size: a.headSize,
                            color: const Color(0xFF0F1117),
                            shadows: [
                              Shadow(
                                color: Colors.white.withValues(alpha: 0.55),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

typedef F2lCube3dWidget = Cube3dWidget;
