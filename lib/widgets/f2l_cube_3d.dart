import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../models/cube_simulator.dart';
import '../theme/app_theme.dart';

/// Universal isometric 3D Rubik's Cube widget showing Top (U), Front (F), and
/// Right (R) faces simultaneously for all steps (1st Layer, 2nd Layer, F2L,
/// 3rd Layer OLL, and 3rd Layer PLL) including perspective swap arrows.
class Cube3dWidget extends StatelessWidget {
  final CubePattern pattern;
  final AppSettings? settings;
  final CubeSimulator? simulator;
  final String? activeTurnMove;
  final double turnProgress;
  final double size;
  final bool showSwapHint;

  const Cube3dWidget({
    super.key,
    required this.pattern,
    this.settings,
    this.simulator,
    this.activeTurnMove,
    this.turnProgress = 0.0,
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
    if (simulator != null) {
      return (u: simulator!.u, f: simulator!.f, r: simulator!.r);
    }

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
    final arrows = (simulator == null) ? _buildArrows(faceSize) : const <_Rendered3dArrow>[];
    final textPrimary = AppTheme.textPrimaryOf(context);
    final hintColor = pattern.isFix ? AppTheme.warningAmber : AppTheme.accent;

    final isAnimating =
        activeTurnMove != null && turnProgress > 0.0 && turnProgress < 1.0;
    final eased = isAnimating
        ? Curves.easeInOutCubic.transform(turnProgress)
        : 0.0;
    final pulse = isAnimating ? math.sin(eased * math.pi) : 0.0;
    final turnMatrix = isAnimating
        ? _smoothTurnMatrix(activeTurnMove!, eased)
        : Matrix4.identity();
    final activeMask = isAnimating ? _highlightMask(activeTurnMove!) : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform(
          alignment: Alignment.center,
          transform: turnMatrix,
          child: Transform.scale(
            scale: 1.0 + (pulse * 0.06),
            child: SizedBox(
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
                          highlightIndices: activeMask?.u ?? const {},
                          highlightStrength: pulse,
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
                          highlightIndices: activeMask?.f ?? const {},
                          highlightStrength: pulse,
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
                          highlightIndices: activeMask?.r ?? const {},
                          highlightStrength: pulse,
                        ),
                      ),
                    ],
                  ),
                ),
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

  Matrix4 _smoothTurnMatrix(String move, double eased) {
    final base = move.isNotEmpty ? move[0] : '';
    final isPrime = move.contains("'");
    final isDouble = move.contains('2');
    final sign = isPrime ? -1.0 : 1.0;

    // Two-phase smooth sweep: 0 -> +peak (0..0.5), then -peak -> 0 (0.5..1.0)
    // so the midpoint sticker swap feels like a continuous rotation.
    final sweep = eased < 0.5
        ? Curves.easeInCubic.transform(eased * 2.0)
        : -(1.0 - Curves.easeOutCubic.transform((eased - 0.5) * 2.0));
    final magnitude = (isDouble ? 0.34 : 0.24) * sign * sweep;

    final m = Matrix4.identity()..setEntry(3, 2, 0.0014);
    switch (base) {
      case 'R':
      case 'r':
      case 'x':
        m.rotateX(magnitude);
      case 'L':
      case 'M':
        m.rotateX(-magnitude);
      case 'U':
      case 'u':
      case 'y':
        m.rotateY(-magnitude);
      case 'D':
      case 'd':
        m.rotateY(magnitude);
      case 'F':
      case 'z':
        m.rotateZ(magnitude);
      case 'B':
        m.rotateZ(-magnitude);
      default:
        m.rotateY(-magnitude * 0.6);
    }
    return m;
  }

  ({Set<int> u, Set<int> f, Set<int> r}) _highlightMask(String move) {
    final base = move.isNotEmpty ? move[0] : '';
    const all = {0, 1, 2, 3, 4, 5, 6, 7, 8};
    switch (base) {
      case 'U':
        return (u: all, f: {0, 1, 2}, r: {0, 1, 2});
      case 'u':
        return (u: all, f: {0, 1, 2, 3, 4, 5}, r: {0, 1, 2, 3, 4, 5});
      case 'D':
        return (u: const {}, f: {6, 7, 8}, r: {6, 7, 8});
      case 'd':
        return (u: const {}, f: {3, 4, 5, 6, 7, 8}, r: {3, 4, 5, 6, 7, 8});
      case 'R':
        return (u: {2, 5, 8}, f: {2, 5, 8}, r: all);
      case 'r':
        return (u: {1, 2, 4, 5, 7, 8}, f: {1, 2, 4, 5, 7, 8}, r: all);
      case 'L':
        return (u: {0, 3, 6}, f: {0, 3, 6}, r: const {});
      case 'F':
        return (u: {6, 7, 8}, f: all, r: {0, 3, 6});
      case 'B':
        return (u: {0, 1, 2}, f: const {}, r: {2, 5, 8});
      case 'M':
        return (u: {1, 4, 7}, f: {1, 4, 7}, r: const {});
      default:
        return (u: all, f: all, r: all);
    }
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
  final Set<int> highlightIndices;
  final double highlightStrength;

  const _IsometricFaceGrid({
    required this.size,
    required this.colors,
    this.arrows = const [],
    this.highlightIndices = const {},
    this.highlightStrength = 0.0,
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
                  final isHighlighted =
                      highlightIndices.contains(idx) && highlightStrength > 0.02;
                  return Container(
                    width: cellSize,
                    height: cellSize,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(radius),
                      border: isHighlighted
                          ? Border.all(
                              color: AppTheme.accent.withValues(
                                alpha: highlightStrength.clamp(0.0, 1.0),
                              ),
                              width: 1.6,
                            )
                          : null,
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
