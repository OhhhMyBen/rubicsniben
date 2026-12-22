import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';

class TopLayerPatternWidget extends StatelessWidget {
  final CubePattern pattern;
  final AppSettings? settings;
  final double size;
  final bool showSwapHint;

  const TopLayerPatternWidget({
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

  List<_RenderedArrow> _buildArrows({
    required double cellSize,
    required double cellGap,
  }) {
    final arrows = pattern.swapArrows;
    if (arrows.isEmpty) return const [];

    final handledPairs = <String>{};
    final result = <_RenderedArrow>[];

    Offset centerOf(int index) {
      final row = index ~/ 3;
      final col = index % 3;
      final x = col * (cellSize + cellGap) + cellSize / 2;
      final y = row * (cellSize + cellGap) + cellSize / 2;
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
      final length = (fullDist - trim).clamp(10.0, fullDist);
      final angle = math.atan2(dy, dx);
      final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);

      result.add(
        _RenderedArrow(
          midpoint: mid,
          length: length,
          angle: angle,
          isBidirectional: isMutual,
          thickness: (cellSize * 0.1).clamp(2.0, 3.5),
          headSize: (cellSize * 0.42).clamp(9.0, 16.0),
        ),
      );
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final stripThickness = (size * 0.085).clamp(6.0, 14.0);
    final gap = (size * 0.035).clamp(2.5, 6.0);
    final gridSize = size - (stripThickness * 2) - (gap * 2);
    final cellGap = (size * 0.03).clamp(2.0, 5.0);
    final cellSize = (gridSize - (cellGap * 2)) / 3;
    final stickerRadius = (cellSize * 0.22).clamp(3.0, 8.0);
    final stripRadius = (stripThickness * 0.45).clamp(2.0, 6.0);
    final borderColor = AppTheme.borderOf(context);
    final textPrimary = AppTheme.textPrimaryOf(context);

    final resolvedTop =
        pattern.topStrip.map((c) => _resolveColor(context, c)).toList();
    final resolvedBottom =
        pattern.bottomStrip.map((c) => _resolveColor(context, c)).toList();
    final resolvedLeft =
        pattern.leftStrip.map((c) => _resolveColor(context, c)).toList();
    final resolvedRight =
        pattern.rightStrip.map((c) => _resolveColor(context, c)).toList();

    final renderedArrows = _buildArrows(
      cellSize: cellSize,
      cellGap: cellGap,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _HorizontalStrip(
                colors: resolvedTop,
                cellSize: cellSize,
                cellGap: cellGap,
                thickness: stripThickness,
                radius: stripRadius,
              ),
              SizedBox(height: gap),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _VerticalStrip(
                    colors: resolvedLeft,
                    cellSize: cellSize,
                    cellGap: cellGap,
                    thickness: stripThickness,
                    radius: stripRadius,
                  ),
                  SizedBox(width: gap),
                  SizedBox(
                    width: gridSize,
                    height: gridSize,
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
                                final raw = pattern.topGrid[idx];
                                final color = _resolveColor(context, raw);
                                return Container(
                                  width: cellSize,
                                  height: cellSize,
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius:
                                        BorderRadius.circular(stickerRadius),
                                    border: Border.all(
                                      color: borderColor,
                                      width: 1,
                                    ),
                                  ),
                                );
                              }),
                            );
                          }),
                        ),
                        ...renderedArrows.map((a) {
                          final boxHeight = a.headSize;
                          return Positioned(
                            left: a.midpoint.dx - a.length / 2,
                            top: a.midpoint.dy - boxHeight / 2,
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
                                          color: Colors.white
                                              .withValues(alpha: 0.45),
                                          blurRadius: 2,
                                          spreadRadius: 0.5,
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
                                          color: Colors.white
                                              .withValues(alpha: 0.5),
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
                                              color: Colors.white
                                                  .withValues(alpha: 0.5),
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
                  ),
                  SizedBox(width: gap),
                  _VerticalStrip(
                    colors: resolvedRight,
                    cellSize: cellSize,
                    cellGap: cellGap,
                    thickness: stripThickness,
                    radius: stripRadius,
                  ),
                ],
              ),
              SizedBox(height: gap),
              _HorizontalStrip(
                colors: resolvedBottom,
                cellSize: cellSize,
                cellGap: cellGap,
                thickness: stripThickness,
                radius: stripRadius,
              ),
            ],
          ),
        ),
        if (showSwapHint && pattern.swapHint != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppTheme.accent.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.swap_horiz_rounded,
                  size: 16,
                  color: AppTheme.accent,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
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

class _RenderedArrow {
  final Offset midpoint;
  final double length;
  final double angle;
  final bool isBidirectional;
  final double thickness;
  final double headSize;

  const _RenderedArrow({
    required this.midpoint,
    required this.length,
    required this.angle,
    required this.isBidirectional,
    required this.thickness,
    required this.headSize,
  });
}

class _HorizontalStrip extends StatelessWidget {
  final List<Color> colors;
  final double cellSize;
  final double cellGap;
  final double thickness;
  final double radius;

  const _HorizontalStrip({
    required this.colors,
    required this.cellSize,
    required this.cellGap,
    required this.thickness,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Padding(
          padding: EdgeInsets.only(right: i < 2 ? cellGap : 0),
          child: Container(
            width: cellSize,
            height: thickness,
            decoration: BoxDecoration(
              color: colors[i],
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );
      }),
    );
  }
}

class _VerticalStrip extends StatelessWidget {
  final List<Color> colors;
  final double cellSize;
  final double cellGap;
  final double thickness;
  final double radius;

  const _VerticalStrip({
    required this.colors,
    required this.cellSize,
    required this.cellGap,
    required this.thickness,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Padding(
          padding: EdgeInsets.only(bottom: i < 2 ? cellGap : 0),
          child: Container(
            width: thickness,
            height: cellSize,
            decoration: BoxDecoration(
              color: colors[i],
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );
      }),
    );
  }
}
