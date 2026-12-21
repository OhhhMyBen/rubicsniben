import 'package:flutter/material.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';

class TopLayerPatternWidget extends StatelessWidget {
  final CubePattern pattern;
  final double size;
  final bool showSwapHint;

  const TopLayerPatternWidget({
    super.key,
    required this.pattern,
    this.size = 116,
    this.showSwapHint = false,
  });

  @override
  Widget build(BuildContext context) {
    final stripThickness = (size * 0.085).clamp(6.0, 14.0);
    final gap = (size * 0.035).clamp(2.5, 6.0);
    final gridSize = size - (stripThickness * 2) - (gap * 2);
    final cellGap = (size * 0.03).clamp(2.0, 5.0);
    final cellSize = (gridSize - (cellGap * 2)) / 3;
    final stickerRadius = (cellSize * 0.22).clamp(3.0, 8.0);
    final stripRadius = (stripThickness * 0.45).clamp(2.0, 6.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Top (Back) edge strip
              _HorizontalStrip(
                colors: pattern.topStrip,
                cellSize: cellSize,
                cellGap: cellGap,
                thickness: stripThickness,
                radius: stripRadius,
              ),
              SizedBox(height: gap),
              // Middle row: Left strip + 3x3 Top Grid + Right strip
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _VerticalStrip(
                    colors: pattern.leftStrip,
                    cellSize: cellSize,
                    cellGap: cellGap,
                    thickness: stripThickness,
                    radius: stripRadius,
                  ),
                  SizedBox(width: gap),
                  SizedBox(
                    width: gridSize,
                    height: gridSize,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(3, (row) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(3, (col) {
                            final idx = row * 3 + col;
                            final color = pattern.topGrid[idx];
                            final isYellow = color == AppTheme.stickerYellow;
                            return Container(
                              width: cellSize,
                              height: cellSize,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(stickerRadius),
                                border: Border.all(
                                  color: isYellow
                                      ? const Color(0xFFFDE047).withValues(alpha: 0.45)
                                      : AppTheme.border,
                                  width: 1,
                                ),
                              ),
                            );
                          }),
                        );
                      }),
                    ),
                  ),
                  SizedBox(width: gap),
                  _VerticalStrip(
                    colors: pattern.rightStrip,
                    cellSize: cellSize,
                    cellGap: cellGap,
                    thickness: stripThickness,
                    radius: stripRadius,
                  ),
                ],
              ),
              SizedBox(height: gap),
              // Bottom (Front) edge strip
              _HorizontalStrip(
                colors: pattern.bottomStrip,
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
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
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
