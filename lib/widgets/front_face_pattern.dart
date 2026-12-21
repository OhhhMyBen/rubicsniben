import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';

class FrontFacePatternWidget extends StatelessWidget {
  final CubePattern pattern;
  final AppSettings? settings;
  final double size;
  final bool showHint;

  const FrontFacePatternWidget({
    super.key,
    required this.pattern,
    this.settings,
    this.size = 116,
    this.showHint = false,
  });

  Color _resolveColor(BuildContext context, Color raw) {
    if (raw == AppTheme.stickerUnsolved) {
      return AppTheme.unsolvedOf(context);
    }
    return settings?.mapStickerColor(raw) ?? raw;
  }

  @override
  Widget build(BuildContext context) {
    final stripHeight = (size * 0.11).clamp(7.0, 16.0);
    final gap = (size * 0.045).clamp(3.0, 7.0);
    final gridSize = size - stripHeight - gap;
    final cellGap = (size * 0.035).clamp(2.0, 5.0);
    final cellSize = (gridSize - (cellGap * 2)) / 3;
    final stickerRadius = (cellSize * 0.22).clamp(3.0, 8.0);
    final stripRadius = (stripHeight * 0.4).clamp(2.0, 6.0);

    final badgeColor = pattern.isFix ? AppTheme.warningAmber : AppTheme.accent;
    final borderColor = AppTheme.borderOf(context);
    final textPrimary = AppTheme.textPrimaryOf(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: gridSize,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(3, (i) {
                      final raw = pattern.topStrip[i];
                      final color = _resolveColor(context, raw);
                      return Container(
                        width: cellSize,
                        height: stripHeight,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(stripRadius),
                          border: Border.all(
                            color: borderColor,
                            width: 1,
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: gap),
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
                            final raw = pattern.topGrid[idx];
                            final color = _resolveColor(context, raw);
                            return Container(
                              width: cellSize,
                              height: cellSize,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(stickerRadius),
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
                  ),
                ],
              ),
              if (pattern.frontIndicator != null)
                _buildIndicatorBadge(
                  context: context,
                  indicator: pattern.frontIndicator!,
                  badgeColor: badgeColor,
                  size: size,
                ),
            ],
          ),
        ),
        if (showHint && pattern.swapHint != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: badgeColor.withValues(alpha: 0.45)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _iconForIndicator(pattern.frontIndicator),
                  size: 16,
                  color: badgeColor,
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

  IconData _iconForIndicator(FrontMoveIndicator? indicator) {
    switch (indicator) {
      case FrontMoveIndicator.downToSlot:
        return Icons.arrow_downward_rounded;
      case FrontMoveIndicator.cornerRight:
      case FrontMoveIndicator.cornerFront:
      case FrontMoveIndicator.cornerUp:
        return Icons.south_east_rounded;
      case FrontMoveIndicator.edgeRight:
        return Icons.subdirectory_arrow_right_rounded;
      case FrontMoveIndicator.edgeLeft:
        return Icons.subdirectory_arrow_left_rounded;
      case FrontMoveIndicator.fixPopOut:
        return Icons.north_east_rounded;
      case FrontMoveIndicator.fixFlipEdge:
        return Icons.sync_rounded;
      case null:
        return Icons.arrow_forward_rounded;
    }
  }

  Widget _buildIndicatorBadge({
    required BuildContext context,
    required FrontMoveIndicator indicator,
    required Color badgeColor,
    required double size,
  }) {
    final badgeSize = (size * 0.23).clamp(18.0, 32.0);
    final iconSize = (badgeSize * 0.65).clamp(12.0, 20.0);

    final Alignment alignment;
    switch (indicator) {
      case FrontMoveIndicator.downToSlot:
      case FrontMoveIndicator.fixFlipEdge:
        alignment = Alignment.center;
        break;
      case FrontMoveIndicator.cornerRight:
      case FrontMoveIndicator.cornerFront:
      case FrontMoveIndicator.cornerUp:
      case FrontMoveIndicator.edgeRight:
      case FrontMoveIndicator.fixPopOut:
        alignment = Alignment.centerRight;
        break;
      case FrontMoveIndicator.edgeLeft:
        alignment = Alignment.centerLeft;
        break;
    }

    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            color: AppTheme.bgOf(context).withValues(alpha: 0.92),
            shape: BoxShape.circle,
            border: Border.all(color: badgeColor, width: 1.5),
          ),
          child: Icon(
            _iconForIndicator(indicator),
            size: iconSize,
            color: badgeColor,
          ),
        ),
      ),
    );
  }
}
