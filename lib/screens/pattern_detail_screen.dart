import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../models/cube_simulator.dart';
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

class _PatternDetailScreenState extends State<PatternDetailScreen>
    with SingleTickerProviderStateMixin {
  int _currentMoveIndex = 0;
  late CubeSimulator _simulator;
  late AnimationController _turnController;
  Timer? _betweenMovesTimer;
  bool _isPlaying = false;
  String? _activeTurnMove;
  bool _appliedMidpointMove = false;

  static const List<double> _speedOptions = [0.5, 1.0, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _simulator = CubeSimulator.fromPattern(widget.pattern);
    _turnController = AnimationController(
      vsync: this,
      duration: _durationForSpeed(widget.settings.turnSpeed),
    );
  }

  @override
  void dispose() {
    _betweenMovesTimer?.cancel();
    _turnController.dispose();
    super.dispose();
  }

  Duration _durationForSpeed(double speed) {
    final ms = (640 / speed).round().clamp(200, 1500);
    return Duration(milliseconds: ms);
  }

  void _triggerHaptic() {
    if (widget.settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  void _rebuildSimulatorUpTo(int moveCount) {
    _simulator = CubeSimulator.fromPattern(widget.pattern);
    if (moveCount > 0) {
      _simulator.applyMoves(widget.pattern.moves.sublist(0, moveCount));
    }
  }

  void _stopPlayback() {
    _betweenMovesTimer?.cancel();
    _turnController.stop();
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _activeTurnMove = null;
      });
    }
  }

  void _togglePlay() {
    if (_isPlaying) {
      _stopPlayback();
      return;
    }

    _triggerHaptic();
    if (_currentMoveIndex >= widget.pattern.moves.length - 1 &&
        _activeTurnMove == null) {
      // Restart from move 0 if already at the end
      _rebuildSimulatorUpTo(0);
      _currentMoveIndex = 0;
    } else {
      _rebuildSimulatorUpTo(_currentMoveIndex);
    }

    setState(() {
      _isPlaying = true;
    });
    _animateCurrentMove();
  }

  Future<void> _animateCurrentMove() async {
    if (!mounted || !_isPlaying) return;
    final moves = widget.pattern.moves;
    if (_currentMoveIndex >= moves.length) {
      _stopPlayback();
      return;
    }

    final move = moves[_currentMoveIndex];
    _turnController.duration = _durationForSpeed(widget.settings.turnSpeed);
    _appliedMidpointMove = false;

    void onTick() {
      if (!mounted || !_isPlaying) return;
      if (!_appliedMidpointMove && _turnController.value >= 0.5) {
        _appliedMidpointMove = true;
        _simulator.applyMove(move);
      }
    }

    _turnController.addListener(onTick);
    setState(() {
      _activeTurnMove = move;
    });

    try {
      await _turnController.forward(from: 0.0);
    } finally {
      _turnController.removeListener(onTick);
    }
    if (!mounted || !_isPlaying) return;

    if (!_appliedMidpointMove) {
      _simulator.applyMove(move);
    }
    _triggerHaptic();
    setState(() {
      _activeTurnMove = null;
      if (_currentMoveIndex < moves.length - 1) {
        _currentMoveIndex++;
      } else {
        _isPlaying = false;
      }
    });

    if (_isPlaying) {
      final pauseMs = (70 / widget.settings.turnSpeed).round().clamp(30, 180);
      _betweenMovesTimer?.cancel();
      _betweenMovesTimer = Timer(Duration(milliseconds: pauseMs), () {
        if (mounted && _isPlaying) {
          _animateCurrentMove();
        }
      });
    }
  }

  void _nextMove() {
    _stopPlayback();
    if (_currentMoveIndex < widget.pattern.moves.length - 1) {
      _triggerHaptic();
      setState(() {
        _currentMoveIndex++;
        _rebuildSimulatorUpTo(_currentMoveIndex);
      });
    }
  }

  void _previousMove() {
    _stopPlayback();
    if (_currentMoveIndex > 0) {
      _triggerHaptic();
      setState(() {
        _currentMoveIndex--;
        _rebuildSimulatorUpTo(_currentMoveIndex);
      });
    }
  }

  void _resetMoves() {
    _stopPlayback();
    _triggerHaptic();
    setState(() {
      _currentMoveIndex = 0;
      _rebuildSimulatorUpTo(0);
    });
  }

  Future<void> _openExpandedFocus() async {
    _stopPlayback();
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
      setState(() {
        _currentMoveIndex = updatedIndex;
        _rebuildSimulatorUpTo(_currentMoveIndex);
      });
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

        final useSim = _isPlaying || _currentMoveIndex > 0;
        final patternWidget = (widget.pattern.is3dF2l ||
                widget.settings.use3dView)
            ? AnimatedBuilder(
                animation: _turnController,
                builder: (context, _) {
                  return Cube3dWidget(
                    pattern: widget.pattern,
                    settings: widget.settings,
                    simulator: useSim ? _simulator : null,
                    activeTurnMove: _activeTurnMove,
                    turnProgress: _turnController.value,
                    size: 140,
                    showSwapHint: widget.settings.showBeginnerHints,
                  );
                },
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
                            _stopPlayback();
                            _triggerHaptic();
                            setState(() {
                              _currentMoveIndex = i;
                              _rebuildSimulatorUpTo(i);
                            });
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

              // Current Move Card + Play/Speed + Expand Focus Button + Controls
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
                    const SizedBox(height: 16),

                    // Turn Speed Selector
                    Row(
                      children: [
                        Text(
                          'Speed:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _speedOptions.map((speed) {
                                final selected =
                                    widget.settings.turnSpeed == speed;
                                final label = speed == 1.0
                                    ? '1x'
                                    : speed == 2.0
                                        ? '2x'
                                        : '${speed}x';
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(label),
                                    selected: selected,
                                    onSelected: (_) =>
                                        widget.settings.setTurnSpeed(speed),
                                    selectedColor:
                                        AppTheme.accent.withValues(alpha: 0.2),
                                    backgroundColor: AppTheme.bgOf(context),
                                    side: BorderSide(
                                      color:
                                          selected ? AppTheme.accent : border,
                                    ),
                                    labelStyle: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? AppTheme.accent
                                          : textSecondary,
                                    ),
                                    showCheckmark: false,
                                    visualDensity: VisualDensity.compact,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Play / Pause + Prev / Reset / Next controls
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _togglePlay,
                          icon: Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 20,
                          ),
                          label: Text(_isPlaying ? 'Pause' : 'Play'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isPlaying
                                ? AppTheme.warningAmber
                                : AppTheme.accent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: isFirst ? null : _previousMove,
                          child: const Icon(Icons.arrow_back_rounded, size: 18),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _resetMoves,
                          child: const Icon(Icons.refresh_rounded, size: 18),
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
                            label: Text(isLast ? 'Done!' : 'Next'),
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
