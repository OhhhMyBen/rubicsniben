import 'package:flutter/material.dart';
import '../data/patterns_data.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';
import '../widgets/front_face_pattern.dart';
import '../widgets/notation_sheet.dart';
import '../widgets/top_layer_pattern.dart';
import 'pattern_detail_screen.dart';

enum _PatternFilter { all, solve, fix }

class PatternListScreen extends StatefulWidget {
  final PatternStep step;
  final String title;
  final String subtitle;

  const PatternListScreen({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
  });

  @override
  State<PatternListScreen> createState() => _PatternListScreenState();
}

class _PatternListScreenState extends State<PatternListScreen> {
  _PatternFilter _filter = _PatternFilter.all;

  bool get _showFilters =>
      widget.step == PatternStep.firstLayer ||
      widget.step == PatternStep.secondLayer;

  @override
  Widget build(BuildContext context) {
    final all = PatternsData.byStep(widget.step);
    final patterns = switch (_filter) {
      _PatternFilter.all => all,
      _PatternFilter.solve => all.where((p) => !p.isFix).toList(),
      _PatternFilter.fix => all.where((p) => p.isFix).toList(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: () => NotationSheet.show(context),
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: 'What do R, U, F mean?',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.subtitle,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            if (_showFilters) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  _FilterPill(
                    label: 'All',
                    selected: _filter == _PatternFilter.all,
                    onTap: () => setState(() => _filter = _PatternFilter.all),
                  ),
                  _FilterPill(
                    label: 'Solve',
                    selected: _filter == _PatternFilter.solve,
                    onTap: () => setState(() => _filter = _PatternFilter.solve),
                  ),
                  _FilterPill(
                    label: 'Fix Mistakes',
                    selected: _filter == _PatternFilter.fix,
                    isAmber: true,
                    onTap: () => setState(() => _filter = _PatternFilter.fix),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Expanded(
              child: GridView.builder(
                itemCount: patterns.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final pattern = patterns[index];
                  return _PatternGridCard(
                    pattern: pattern,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PatternDetailScreen(pattern: pattern),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isAmber;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    this.isAmber = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isAmber ? AppTheme.warningAmber : AppTheme.accent;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: activeColor.withValues(alpha: 0.2),
      backgroundColor: AppTheme.card,
      side: BorderSide(
        color: selected ? activeColor : AppTheme.border,
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? activeColor : AppTheme.textSecondary,
      ),
      showCheckmark: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

class _PatternGridCard extends StatelessWidget {
  final CubePattern pattern;
  final VoidCallback onTap;

  const _PatternGridCard({
    required this.pattern,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final moveCount = pattern.moves.length;
    final moveLabel = moveCount == 1 ? '1 move' : '$moveCount moves';

    return Material(
      color: AppTheme.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: pattern.isFix
                  ? AppTheme.warningAmber.withValues(alpha: 0.55)
                  : AppTheme.border,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (pattern.isFix)
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.warningAmber.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppTheme.warningAmber.withValues(alpha: 0.6),
                      ),
                    ),
                    child: const Text(
                      'FIX',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.warningAmber,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 4),
              Expanded(
                child: Center(
                  child: pattern.isFrontView
                      ? FrontFacePatternWidget(
                          pattern: pattern,
                          size: 102,
                        )
                      : TopLayerPatternWidget(
                          pattern: pattern,
                          size: 102,
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  Text(
                    pattern.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.cardElevated,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Text(
                      moveLabel,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: pattern.isFix
                            ? AppTheme.warningAmber
                            : AppTheme.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
