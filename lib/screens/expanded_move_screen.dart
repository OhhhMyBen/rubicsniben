import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../models/move_explanation.dart';
import '../theme/app_theme.dart';

class ExpandedMoveScreen extends StatefulWidget {
  final CubePattern pattern;
  final int initialIndex;
  final AppSettings? settings;

  const ExpandedMoveScreen({
    super.key,
    required this.pattern,
    required this.initialIndex,
    this.settings,
  });

  @override
  State<ExpandedMoveScreen> createState() => _ExpandedMoveScreenState();
}

class _ExpandedMoveScreenState extends State<ExpandedMoveScreen> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.pattern.moves.length - 1);
  }

  void _triggerHaptic() {
    if (widget.settings?.hapticsEnabled ?? true) {
      HapticFeedback.selectionClick();
    }
  }

  void _prev() {
    if (_index > 0) {
      _triggerHaptic();
      setState(() => _index--);
    }
  }

  void _next() {
    if (_index < widget.pattern.moves.length - 1) {
      _triggerHaptic();
      setState(() => _index++);
    }
  }

  void _close() {
    Navigator.of(context).pop(_index);
  }

  @override
  Widget build(BuildContext context) {
    final moves = widget.pattern.moves;
    final currentMove = moves[_index];
    final explanation = MoveExplanation.describe(currentMove);
    final isFirst = _index == 0;
    final isLast = _index == moves.length - 1;

    final textPrimary = AppTheme.textPrimaryOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);
    final border = AppTheme.borderOf(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _close();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity < -250) {
                _next();
              } else if (velocity > 250) {
                _prev();
              }
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  // Top bar: close / collapse button at top right
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: _close,
                        icon: Icon(
                          Icons.close_fullscreen_rounded,
                          color: textPrimary,
                          size: 26,
                        ),
                        tooltip: 'Collapse',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Full algorithm sequence in large high-contrast monospace text
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: List.generate(moves.length, (i) {
                      final isActive = i == _index;
                      final isDone = i < _index;
                      return GestureDetector(
                        onTap: () {
                          _triggerHaptic();
                          setState(() => _index = i);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppTheme.accent
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isActive
                                  ? AppTheme.accent
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            moves[i],
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: isActive
                                  ? Colors.white
                                  : isDone
                                      ? textSecondary.withValues(alpha: 0.4)
                                      : textPrimary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  // Center: Huge Current Move letter + plain-English meaning
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 36,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppTheme.accent,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              currentMove,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 64,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.accent,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            explanation.plainEnglish,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom: Previous / Next tap controls + compact step counter
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isFirst ? null : _prev,
                          icon: const Icon(Icons.arrow_back_rounded, size: 22),
                          label: const Text('Previous'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: border),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isLast ? null : _next,
                          icon: Icon(
                            isLast
                                ? Icons.check_circle_outline_rounded
                                : Icons.arrow_forward_rounded,
                            size: 22,
                          ),
                          label: Text(isLast ? 'Done!' : 'Next'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Move ${_index + 1} of ${moves.length}',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
