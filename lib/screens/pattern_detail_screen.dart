import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../models/move_explanation.dart';
import '../theme/app_theme.dart';
import '../widgets/f2l_cube_3d.dart';
import '../widgets/front_face_pattern.dart';
import '../widgets/move_chip.dart';
import '../widgets/notation_sheet.dart';
import '../widgets/orientation_mini_cube.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/top_layer_pattern.dart';
import 'expanded_move_screen.dart';

class PatternDetailScreen extends StatefulWidget {
  final CubePattern pattern;
  final AppSettings settings;

  const PatternDetailScreen({
    super.key,
    required this.pattern,
    required this.settings,
  });

  @override
  State<PatternDetailScreen> createState() => _PatternDetailScreenState();
}

class _PatternDetailScreenState extends State<PatternDetailScreen> {
  int _currentMoveIndex = 0;

  void _triggerHaptic() {
    if (widget.settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  void _nextMove() {
    if (_currentMoveIndex < widget.pattern.moves.length - 1) {
      _triggerHaptic();
      setState(() => _currentMoveIndex++);
    }
  }

  void _previousMove() {
    if (_currentMoveIndex > 0) {
      _triggerHaptic();
      setState(() => _currentMoveIndex--);
    }
  }

  void _resetMoves() {
    _triggerHaptic();
    setState(() => _currentMoveIndex = 0);
  }

  Future<void> _openExpandedFocus() async {
    final updatedIndex = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ExpandedMoveScreen(
          pattern: widget.pattern,
          initialIndex: _currentMoveIndex,
          settings: widget.settings,
        ),
      ),
    );
    if (updatedIndex != null && mounted) {
      setState(() => _currentMoveIndex = updatedIndex);
    }
  }

  Future<void> _copyMoves() async {
    await Clipboard.setData(ClipboardData(text: widget.pattern.formula));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied: ${widget.pattern.formula}'),
        backgroundColor: AppTheme.elevatedOf(context),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moves = widget.pattern.moves;
    final currentMove = moves[_currentMoveIndex];
    final explanation = MoveExplanation.describe(currentMove);
    final isFirst = _currentMoveIndex == 0;
    final isLast = _currentMoveIndex == moves.length - 1;

    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final border = AppTheme.borderOf(context);
        final cardColor = AppTheme.cardOf(context);
        final textPrimary = AppTheme.textPrimaryOf(context);
        final textSecondary = AppTheme.textSecondaryOf(context);
        final displayName = widget.settings.adaptColorText(widget.pattern.name);
        final displayHoldTip =
            widget.settings.adaptColorText(widget.pattern.holdTip);

        final patternWidget = (widget.pattern.is3dF2l || widget.settings.use3dView)
            ? Cube3dWidget(
                pattern: widget.pattern,
                settings: widget.settings,
                size: 140,
                showSwapHint: widget.settings.showBeginnerHints,
              )
            : widget.pattern.isFrontView
                ? FrontFacePatternWidget(
                    pattern: widget.pattern,
                    settings: widget.settings,
                    size: 140,
                    showHint: widget.settings.showBeginnerHints,
                  )
                : TopLayerPatternWidget(
                    pattern: widget.pattern,
                    settings: widget.settings,
                    size: 140,
                    showSwapHint: widget.settings.showBeginnerHints,
                  );

        final orientationWidget = OrientationMiniCubeWidget(
          pattern: widget.pattern,
          settings: widget.settings,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(displayName),
            actions: [
              IconButton(
                onPressed: () =>
                    NotationSheet.show(context, settings: widget.settings),
                icon: const Icon(Icons.help_outline_rounded),
                tooltip: 'Notation Legend',
              ),
              IconButton(
                onPressed: () => SettingsSheet.show(context, widget.settings),
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Settings',
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Pattern Diagram + OrientationMiniCubeWidget side-by-side
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.pattern.isFix
                        ? AppTheme.warningAmber.withValues(alpha: 0.55)
                        : border,
                  ),
                ),
                child: Column(
                  children: [
                    if (widget.pattern.isFix) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.warningAmber.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.warningAmber.withValues(alpha: 0.6),
                            ),
                          ),
                          child: const Text(
                            'FIX STUCK / FLIPPED PIECE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.warningAmber,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 310) {
                          return Column(
                            children: [
                              patternWidget,
                              const SizedBox(height: 14),
                              orientationWidget,
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Center(child: patternWidget),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 5,
                              child: orientationWidget,
                            ),
                          ],
                        );
                      },
                    ),
                    if (widget.settings.showBeginnerHints) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.bgOf(context),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.pan_tool_alt_rounded,
                              size: 18,
                              color: AppTheme.stickerYellow,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'How to Hold It',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.stickerYellow,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    displayHoldTip,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: textPrimary,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Full Algorithm Chips + Copy Button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Moves (${_currentMoveIndex + 1} of ${moves.length})',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textSecondary,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _copyMoves,
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Copy Moves'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.accent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(moves.length, (i) {
                        return MoveChip(
                          move: moves[i],
                          isActive: i == _currentMoveIndex,
                          isCompleted: i < _currentMoveIndex,
                          onTap: () {
                            _triggerHaptic();
                            setState(() => _currentMoveIndex = i);
                          },
                        );
                      }),
                    ),
                    if (widget.pattern.altAlgorithm != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Alt: ${widget.pattern.altAlgorithm}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Current Move Card + Expand Focus Button + Controls
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'CURRENT MOVE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.accent,
                            letterSpacing: 0.8,
                          ),
                        ),
                        IconButton(
                          onPressed: _openExpandedFocus,
                          icon: const Icon(
                            Icons.open_in_full_rounded,
                            size: 20,
                            color: AppTheme.accent,
                          ),
                          tooltip: 'Expanded Focus View',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.accent),
                          ),
                          child: Text(
                            currentMove,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            widget.settings.showBeginnerHints
                                ? explanation.plainEnglish
                                : explanation.shortTitle,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: isFirst ? null : _previousMove,
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: const Text('Prev'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _resetMoves,
                          child: const Icon(Icons.refresh_rounded, size: 20),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: isLast ? null : _nextMove,
                            icon: Icon(
                              isLast
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                            label: Text(isLast ? 'Done!' : 'Next Move'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
