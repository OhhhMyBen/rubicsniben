import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/cube_move.dart';
import '../models/cube_state.dart';
import '../solver/lbl_solver.dart';
import '../theme/app_theme.dart';
import '../widgets/cube_3d_widget.dart';

class SolverScreen extends StatefulWidget {
  final CubeState cubeState;
  final List<CubeMove> scrambleHistory;
  final double defaultSpeed;
  final bool hapticsEnabled;
  final VoidCallback onOpenSettings;
  final VoidCallback onStateChanged;

  const SolverScreen({
    super.key,
    required this.cubeState,
    required this.scrambleHistory,
    required this.defaultSpeed,
    required this.hapticsEnabled,
    required this.onOpenSettings,
    required this.onStateChanged,
  });

  @override
  State<SolverScreen> createState() => _SolverScreenState();
}

class _SolverScreenState extends State<SolverScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<CubeMove> _queue = [];
  CubeMove? _activeMove;
  bool _isReverse = false;

  List<CubeMove> _solution = [];
  int _stepIndex = 0;
  bool _isPlaying = false;
  late double _speed;

  @override
  void initState() {
    super.initState();
    _speed = widget.defaultSpeed;
    _controller = AnimationController(
      vsync: this,
      duration: _durationForSpeed(_speed),
    )
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _onMoveAnimationFinished();
        }
      });
  }

  Duration _durationForSpeed(double speed) {
    final ms = (320 / speed).round().clamp(100, 1400);
    return Duration(milliseconds: ms);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _enqueueMove(CubeMove move, {bool reverse = false}) {
    _queue.add(move);
    if (_activeMove == null) {
      _startNextQueuedMove(reverse: reverse);
    }
  }

  void _startNextQueuedMove({bool reverse = false}) {
    if (_queue.isEmpty) {
      _activeMove = null;
      if (_isPlaying && _stepIndex < _solution.length) {
        _stepForward();
      } else if (_stepIndex >= _solution.length) {
        setState(() => _isPlaying = false);
      }
      return;
    }
    _activeMove = _queue.removeAt(0);
    _isReverse = reverse;
    _controller.duration = _durationForSpeed(_speed);
    _controller.forward(from: 0.0);
  }

  void _onMoveAnimationFinished() {
    if (_activeMove != null) {
      final applied = _isReverse ? _activeMove!.inverse : _activeMove!;
      widget.cubeState.applyMove(applied);
      if (widget.hapticsEnabled) HapticFeedback.lightImpact();
      widget.onStateChanged();
    }
    _activeMove = null;
    _startNextQueuedMove();
  }

  void _scramble() {
    _stopPlayback();
    widget.scrambleHistory.clear();
    final moves = CubeState.generateScramble(length: 20);
    widget.scrambleHistory.addAll(moves);
    for (final m in moves) {
      widget.cubeState.applyMove(m);
    }
    _solution = [];
    _stepIndex = 0;
    setState(() {});
  }

  void _reset() {
    _stopPlayback();
    final solved = CubeState.solved();
    for (final f in CubeFace.values) {
      widget.cubeState.stickers[f] = List.from(solved.stickers[f]!);
    }
    widget.scrambleHistory.clear();
    _solution = [];
    _stepIndex = 0;
    setState(() {});
  }

  void _solve() {
    if (widget.cubeState.isSolved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cube is already solved!')),
      );
      return;
    }
    _stopPlayback();
    _solution = CubeSolver.solve(
      widget.cubeState,
      scrambleHistory: widget.scrambleHistory,
    );
    _stepIndex = 0;
    setState(() {});
  }

  void _stopPlayback() {
    _isPlaying = false;
    _queue.clear();
    if (_controller.isAnimating) {
      _controller.stop();
      _activeMove = null;
    }
  }

  void _togglePlayPause() {
    if (_solution.isEmpty) _solve();
    if (_solution.isEmpty) return;

    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying && _activeMove == null && _stepIndex < _solution.length) {
      _stepForward();
    }
  }

  void _stepForward() {
    if (_stepIndex >= _solution.length || _activeMove != null) return;
    final move = _solution[_stepIndex++];
    _enqueueMove(move);
    setState(() {});
  }

  void _stepBackward() {
    if (_stepIndex <= 0 || _activeMove != null) return;
    _stepIndex--;
    final move = _solution[_stepIndex];
    _enqueueMove(move.inverse, reverse: false);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final currentMove =
        (_stepIndex < _solution.length) ? _solution[_stepIndex] : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _scramble,
                    icon: const Icon(Icons.shuffle, size: 18),
                    label: const Text('Scramble'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: _solve,
                icon: const Icon(Icons.auto_fix_high, size: 18),
                label: const Text('Solve'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.darkBorder),
              ),
              child: Cube3DWidget(
                cubeState: widget.cubeState,
                activeMove: _activeMove,
                turnProgress: _controller.value,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      currentMove?.notation ?? 'âœ“',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF001C46),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentMove?.humanTitle ?? 'Ready to Solve',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          currentMove?.hint ??
                              'Tap Scramble or Input Cube to begin.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$_stepIndex / ${_solution.length}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (_solution.isNotEmpty)
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _solution.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (_, i) {
                  final active = i == _stepIndex;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: active
                          ? AppTheme.primaryAccent
                          : AppTheme.darkCardElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.darkBorder),
                    ),
                    child: Text(
                      _solution[i].notation,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: active ? const Color(0xFF001C46) : Colors.white,
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        onPressed: _stepBackward,
                        icon: const Icon(Icons.skip_previous),
                      ),
                      const SizedBox(width: 12),
                      IconButton.filled(
                        onPressed: _togglePlayPause,
                        icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                      ),
                      const SizedBox(width: 12),
                      IconButton.filledTonal(
                        onPressed: _stepForward,
                        icon: const Icon(Icons.skip_next),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('Speed', style: TextStyle(fontSize: 12)),
                      Expanded(
                        child: Slider(
                          value: _speed,
                          min: 0.25,
                          max: 2.0,
                          divisions: 7,
                          onChanged: (v) => setState(() => _speed = v),
                        ),
                      ),
                      Text('${_speed.toStringAsFixed(2)}x',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
