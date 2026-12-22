import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

enum _TimerPhase {
  idle,
  holdingNotReady,
  holdingReady,
  running,
}

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final Stopwatch _stopwatch = Stopwatch();
  final List<Duration> _solves = [];

  Timer? _holdTimer;
  Timer? _tickTimer;
  _TimerPhase _phase = _TimerPhase.idle;
  Duration _currentElapsed = Duration.zero;
  bool _hideWhileRunning = false;
  bool _ignoreNextPointerUp = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _tickTimer?.cancel();
    _stopwatch.stop();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_phase == _TimerPhase.running) {
      _stopTimer();
      _ignoreNextPointerUp = true;
      return;
    }

    if (_phase != _TimerPhase.idle) return;

    setState(() {
      _phase = _TimerPhase.holdingNotReady;
    });

    _holdTimer?.cancel();
    _holdTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || _phase != _TimerPhase.holdingNotReady) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _phase = _TimerPhase.holdingReady;
      });
    });
  }

  void _onPointerUp(PointerUpEvent event) {
    if (_ignoreNextPointerUp) {
      _ignoreNextPointerUp = false;
      return;
    }

    _holdTimer?.cancel();

    if (_phase == _TimerPhase.holdingReady) {
      _startTimer();
    } else if (_phase == _TimerPhase.holdingNotReady) {
      setState(() {
        _phase = _TimerPhase.idle;
      });
    }
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _holdTimer?.cancel();
    if (_phase == _TimerPhase.holdingNotReady ||
        _phase == _TimerPhase.holdingReady) {
      setState(() {
        _phase = _TimerPhase.idle;
      });
    }
  }

  void _startTimer() {
    _stopwatch.reset();
    _stopwatch.start();
    setState(() {
      _currentElapsed = Duration.zero;
      _phase = _TimerPhase.running;
    });

    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(milliseconds: 25), (_) {
      if (!mounted || !_stopwatch.isRunning) return;
      setState(() {
        _currentElapsed = _stopwatch.elapsed;
      });
    });
  }

  void _stopTimer() {
    _tickTimer?.cancel();
    _stopwatch.stop();
    final recorded = _stopwatch.elapsed;
    HapticFeedback.lightImpact();
    setState(() {
      _currentElapsed = recorded;
      _phase = _TimerPhase.idle;
      _solves.insert(0, recorded);
    });
  }

  void _deleteSolve(int index) {
    setState(() {
      _solves.removeAt(index);
    });
  }

  void _clearSolves() {
    setState(() {
      _solves.clear();
      _currentElapsed = Duration.zero;
    });
  }

  String _formatDuration(Duration d) {
    final totalSeconds = d.inMilliseconds / 1000.0;
    if (totalSeconds >= 60) {
      final mins = d.inMinutes;
      final secs = (d.inMilliseconds % 60000) / 1000.0;
      return '$mins:${secs.toStringAsFixed(2).padLeft(5, '0')}';
    }
    return totalSeconds.toStringAsFixed(2);
  }

  Duration? get _bestSolve {
    if (_solves.isEmpty) return null;
    return _solves.reduce((a, b) => a < b ? a : b);
  }

  Duration? get _meanSolve {
    if (_solves.isEmpty) return null;
    final totalMs = _solves.fold<int>(0, (sum, d) => sum + d.inMilliseconds);
    return Duration(milliseconds: (totalMs / _solves.length).round());
  }

  Duration? _trimmedAverage(int count) {
    if (_solves.length < count) return null;
    final recent = _solves.take(count).toList()..sort();
    // Standard WCA Ao5 / Ao12 drops 1 fastest and 1 slowest
    final trimmed = recent.sublist(1, recent.length - 1);
    final totalMs = trimmed.fold<int>(0, (sum, d) => sum + d.inMilliseconds);
    return Duration(milliseconds: (totalMs / trimmed.length).round());
  }

  Color _timerTextColor(BuildContext context) {
    switch (_phase) {
      case _TimerPhase.holdingNotReady:
        return AppTheme.stickerRed;
      case _TimerPhase.holdingReady:
        return AppTheme.stickerGreen;
      case _TimerPhase.running:
        return AppTheme.accent;
      case _TimerPhase.idle:
        return AppTheme.textPrimaryOf(context);
    }
  }

  String get _statusHint {
    switch (_phase) {
      case _TimerPhase.idle:
        return 'Long press & release to start';
      case _TimerPhase.holdingNotReady:
        return 'Keep holding...';
      case _TimerPhase.holdingReady:
        return 'Ready! Release to start';
      case _TimerPhase.running:
        return 'Tap anywhere on screen to stop';
    }
  }

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);
    final cardColor = AppTheme.cardOf(context);
    final border = AppTheme.borderOf(context);
    final bg = AppTheme.bgOf(context);

    final isRunning = _phase == _TimerPhase.running;
    final displayTime = (isRunning && _hideWhileRunning)
        ? 'Solving...'
        : _formatDuration(_currentElapsed);

    final best = _bestSolve;
    final mean = _meanSolve;
    final ao5 = _trimmedAverage(5);
    final ao12 = _trimmedAverage(12);

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: isRunning ? _onPointerDown : null,
      child: Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              // Left / Main Timer Touch Zone
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    // Top bar (hidden/disabled during run so taps anywhere stop)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: isRunning
                                ? null
                                : () => Navigator.of(context).pop(),
                            icon: Icon(
                              Icons.arrow_back_rounded,
                              color: textPrimary,
                            ),
                            tooltip: 'Back',
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Cube Timer',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const Spacer(),
                          FilterChip(
                            label: Text(
                              _hideWhileRunning ? 'Time Hidden' : 'Hide Time',
                            ),
                            avatar: Icon(
                              _hideWhileRunning
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              size: 16,
                              color: _hideWhileRunning
                                  ? AppTheme.accent
                                  : textSecondary,
                            ),
                            selected: _hideWhileRunning,
                            onSelected: isRunning
                                ? null
                                : (v) => setState(() => _hideWhileRunning = v),
                            selectedColor:
                                AppTheme.accent.withValues(alpha: 0.18),
                            backgroundColor: cardColor,
                            side: BorderSide(
                              color:
                                  _hideWhileRunning ? AppTheme.accent : border,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _hideWhileRunning
                                  ? AppTheme.accent
                                  : textSecondary,
                            ),
                            showCheckmark: false,
                          ),
                        ],
                      ),
                    ),

                    // Big touch pad for Long Press -> Release -> Start
                    Expanded(
                      child: Listener(
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: isRunning ? null : _onPointerDown,
                        onPointerUp: _onPointerUp,
                        onPointerCancel: _onPointerCancel,
                        child: Container(
                          margin: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: _phase == _TimerPhase.holdingReady
                                  ? AppTheme.stickerGreen
                                  : _phase == _TimerPhase.holdingNotReady
                                      ? AppTheme.stickerRed
                                      : isRunning
                                          ? AppTheme.accent
                                          : border,
                              width: _phase == _TimerPhase.idle ? 1 : 2,
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  displayTime,
                                  style: TextStyle(
                                    fontFamily: (isRunning && _hideWhileRunning)
                                        ? null
                                        : 'monospace',
                                    fontSize: (isRunning && _hideWhileRunning)
                                        ? 42
                                        : 68,
                                    fontWeight: FontWeight.w800,
                                    color: _timerTextColor(context),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _statusHint,
                                  style: TextStyle(
                                    fontSize: 14,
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
                  ],
                ),
              ),

              // Right Panel: Stats + Solve Log
              Container(
                width: 260,
                margin: const EdgeInsets.fromLTRB(0, 12, 12, 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Solves (${_solves.length})',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        if (_solves.isNotEmpty && !isRunning)
                          TextButton(
                            onPressed: _clearSolves,
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.stickerRed,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Clear',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Stats 2x2 grid
                    Row(
                      children: [
                        _StatBox(
                          label: 'Best',
                          value: best == null ? '--' : _formatDuration(best),
                          bg: bg,
                          border: border,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        const SizedBox(width: 8),
                        _StatBox(
                          label: 'Mean',
                          value: mean == null ? '--' : _formatDuration(mean),
                          bg: bg,
                          border: border,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _StatBox(
                          label: 'Ao5',
                          value: ao5 == null ? '--' : _formatDuration(ao5),
                          bg: bg,
                          border: border,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        const SizedBox(width: 8),
                        _StatBox(
                          label: 'Ao12',
                          value: ao12 == null ? '--' : _formatDuration(ao12),
                          bg: bg,
                          border: border,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: border),
                    const SizedBox(height: 8),
                    Expanded(
                      child: _solves.isEmpty
                          ? Center(
                              child: Text(
                                'No solves logged yet',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: textSecondary,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _solves.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 6),
                              itemBuilder: (context, index) {
                                final solveNumber = _solves.length - index;
                                final timeText = _formatDuration(_solves[index]);
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: border),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        '#$solveNumber',
                                        style: TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 12,
                                          color: textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          timeText,
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (!isRunning)
                                        InkWell(
                                          onTap: () => _deleteSolve(index),
                                          child: Icon(
                                            Icons.close_rounded,
                                            size: 16,
                                            color: textSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  const _StatBox({
    required this.label,
    required this.value,
    required this.bg,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
