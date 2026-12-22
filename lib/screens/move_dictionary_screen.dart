import 'dart:async';
import 'package:flutter/material.dart';
import '../data/notation_data.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../models/cube_simulator.dart';
import '../models/move_explanation.dart';
import '../theme/app_theme.dart';
import '../widgets/f2l_cube_3d.dart';

class MoveDictionaryScreen extends StatefulWidget {
  final AppSettings settings;

  const MoveDictionaryScreen({
    super.key,
    required this.settings,
  });

  @override
  State<MoveDictionaryScreen> createState() => _MoveDictionaryScreenState();
}

class _MoveDictionaryScreenState extends State<MoveDictionaryScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _categories = [
    'All',
    'Basic (R U F L D)',
    'Slice & Wide (M r u d)',
    'Rotations (x y)',
  ];

  static const CubePattern _solvedReferencePattern = CubePattern(
    id: 'move_dict_ref',
    name: 'Solved Reference',
    subtitle: 'Move Demo',
    step: PatternStep.thirdLayerPll,
    topGrid: [
      AppTheme.stickerYellow, AppTheme.stickerYellow, AppTheme.stickerYellow,
      AppTheme.stickerYellow, AppTheme.stickerYellow, AppTheme.stickerYellow,
      AppTheme.stickerYellow, AppTheme.stickerYellow, AppTheme.stickerYellow,
    ],
    topStrip: [
      AppTheme.stickerBlue, AppTheme.stickerBlue, AppTheme.stickerBlue,
    ],
    bottomStrip: [
      AppTheme.stickerGreen, AppTheme.stickerGreen, AppTheme.stickerGreen,
    ],
    leftStrip: [
      AppTheme.stickerOrange, AppTheme.stickerOrange, AppTheme.stickerOrange,
    ],
    rightStrip: [
      AppTheme.stickerRed, AppTheme.stickerRed, AppTheme.stickerRed,
    ],
    moves: ['R'],
    holdTip: '',
    topLabel: 'Yellow',
    frontLabel: 'Green',
    orientationTip: '',
    topFaceColor: AppTheme.stickerYellow,
    frontFaceColor: AppTheme.stickerGreen,
  );

  String _query = '';
  String _selectedCategory = 'All';
  MoveExplanation _selectedMove = NotationData.legendMoves.first;

  late CubeSimulator _simulator;
  late AnimationController _turnController;
  Timer? _resetTimer;
  String? _activeTurnMove;
  bool _appliedMidpoint = false;

  @override
  void initState() {
    super.initState();
    _simulator = CubeSimulator.fromPattern(_solvedReferencePattern);
    _turnController = AnimationController(
      vsync: this,
      duration: _durationForSpeed(widget.settings.turnSpeed),
    );
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _turnController.dispose();
    super.dispose();
  }

  Duration _durationForSpeed(double speed) {
    final ms = (680 / speed).round().clamp(220, 1500);
    return Duration(milliseconds: ms);
  }

  bool _matchesCategory(String move) {
    if (_selectedCategory == 'All') return true;
    final base = move.isNotEmpty ? move[0] : '';
    switch (_selectedCategory) {
      case 'Basic (R U F L D)':
        return ['R', 'U', 'F', 'L', 'D'].contains(base);
      case 'Slice & Wide (M r u d)':
        return ['M', 'r', 'u', 'd'].contains(base);
      case 'Rotations (x y)':
        return ['x', 'y', 'z'].contains(base);
      default:
        return true;
    }
  }

  List<MoveExplanation> get _filteredMoves {
    final q = _query.trim().toLowerCase();
    return NotationData.legendMoves.where((item) {
      if (!_matchesCategory(item.move)) return false;
      if (q.isEmpty) return true;
      return item.move.toLowerCase().contains(q) ||
          item.shortTitle.toLowerCase().contains(q) ||
          item.plainEnglish.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _playMove(MoveExplanation item) async {
    _resetTimer?.cancel();
    _turnController.stop();

    setState(() {
      _selectedMove = item;
      _simulator = CubeSimulator.fromPattern(_solvedReferencePattern);
      _activeTurnMove = item.move;
      _appliedMidpoint = false;
    });

    _turnController.duration = _durationForSpeed(widget.settings.turnSpeed);

    void onTick() {
      if (!mounted) return;
      if (!_appliedMidpoint && _turnController.value >= 0.5) {
        _appliedMidpoint = true;
        _simulator.applyMove(item.move);
      }
    }

    _turnController.addListener(onTick);
    try {
      await _turnController.forward(from: 0.0);
    } finally {
      _turnController.removeListener(onTick);
    }
    if (!mounted) return;

    if (!_appliedMidpoint) {
      _simulator.applyMove(item.move);
    }
    setState(() {
      _activeTurnMove = null;
    });
  }

  void _resetDemoCube() {
    _resetTimer?.cancel();
    _turnController.stop();
    setState(() {
      _simulator = CubeSimulator.fromPattern(_solvedReferencePattern);
      _activeTurnMove = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);
    final border = AppTheme.borderOf(context);
    final cardColor = AppTheme.cardOf(context);
    final bg = AppTheme.bgOf(context);
    final moves = _filteredMoves;

    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Move Dictionary (3D)'),
          ),
          body: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _query = value;
                      final list = _filteredMoves;
                      if (list.isNotEmpty &&
                          !list.any((m) => m.move == _selectedMove.move)) {
                        _selectedMove = list.first;
                        _simulator = CubeSimulator.fromPattern(
                          _solvedReferencePattern,
                        );
                      }
                    });
                  },
                  style: TextStyle(color: textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search move (e.g. M, R\', U2, F)...',
                    hintStyle: TextStyle(color: textSecondary, fontSize: 14),
                    prefixIcon:
                        Icon(Icons.search_rounded, color: textSecondary),
                    filled: true,
                    fillColor: cardColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.accent,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Category filter chips
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final selected = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _selectedCategory = cat;
                          final list = _filteredMoves;
                          if (list.isNotEmpty &&
                              !list.any((m) => m.move == _selectedMove.move)) {
                            _selectedMove = list.first;
                            _simulator = CubeSimulator.fromPattern(
                              _solvedReferencePattern,
                            );
                          }
                        });
                      },
                      selectedColor: AppTheme.accent.withValues(alpha: 0.2),
                      backgroundColor: cardColor,
                      side: BorderSide(
                        color: selected ? AppTheme.accent : border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? AppTheme.accent : textSecondary,
                      ),
                      showCheckmark: false,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Smooth 3D Animation Stage for Selected Move
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedBuilder(
                      animation: _turnController,
                      builder: (context, _) {
                        return Cube3dWidget(
                          pattern: _solvedReferencePattern,
                          settings: widget.settings,
                          simulator: _simulator,
                          activeTurnMove: _activeTurnMove,
                          turnProgress: _turnController.value,
                          size: 112,
                        );
                      },
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.accent.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.accent),
                                ),
                                child: Text(
                                  _selectedMove.move,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.accent,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedMove.shortTitle,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _selectedMove.plainEnglish,
                            style: TextStyle(
                              fontSize: 12,
                              color: textSecondary,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => _playMove(_selectedMove),
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 18,
                                ),
                                label: const Text('Animate'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: _resetDemoCube,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  minimumSize: Size.zero,
                                ),
                                child: const Icon(
                                  Icons.refresh_rounded,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Move List
              Expanded(
                child: moves.isEmpty
                    ? Center(
                        child: Text(
                          'No matching moves found.',
                          style: TextStyle(color: textSecondary, fontSize: 14),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: moves.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = moves[index];
                          final isSelected = item.move == _selectedMove.move;
                          return Material(
                            color: isSelected
                                ? AppTheme.accent.withValues(alpha: 0.12)
                                : cardColor,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: () => _playMove(item),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color:
                                        isSelected ? AppTheme.accent : border,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: border),
                                      ),
                                      child: Text(
                                        item.move,
                                        style: const TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.accent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.shortTitle,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.plainEnglish,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.play_circle_outline_rounded,
                                      color: AppTheme.accent,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
