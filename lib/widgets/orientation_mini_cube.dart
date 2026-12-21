import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';

class OrientationMiniCubeWidget extends StatelessWidget {
  final CubePattern pattern;
  final AppSettings? settings;

  const OrientationMiniCubeWidget({
    super.key,
    required this.pattern,
    this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final bg = AppTheme.bgOf(context);
    final border = AppTheme.borderOf(context);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);

    final topColor =
        settings?.mapStickerColor(pattern.topFaceColor) ?? pattern.topFaceColor;
    final frontColor =
        settings?.mapStickerColor(pattern.frontFaceColor) ??
        pattern.frontFaceColor;

    final topText =
        settings?.adaptColorText(pattern.topLabel) ?? pattern.topLabel;
    final frontText =
        settings?.adaptColorText(pattern.frontLabel) ?? pattern.frontLabel;
    final tipText =
        settings?.adaptColorText(pattern.orientationTip) ??
        pattern.orientationTip;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'WHICH SIDE FACES YOU',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: textSecondary,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),
          // TOP face indicator
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: topColor,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: border),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'TOP: $topText',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // FRONT (Face You) mini 2D face + forward arrow
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.accent.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: frontColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: border),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Flexible(
                      child: Text(
                        'FRONT (Face You)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  frontText,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Icon(
                  Icons.arrow_downward_rounded,
                  size: 16,
                  color: AppTheme.accent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.elevatedOf(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              tipText,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
