import 'package:flutter/material.dart';
import '../data/patterns_data.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';
import '../widgets/f2l_cube_3d.dart';
import '../widgets/front_face_pattern.dart';
import '../widgets/notation_sheet.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/top_layer_pattern.dart';
import 'pattern_detail_screen.dart';

enum _PatternFilter { all, solve, fix }

class PatternListScreen extends StatefulWidget {
  final AppSettings settings;
  final PatternStep step;
  final String title;
  final String subtitle;

  const PatternListScreen({
    super.key,
    required this.settings,
    required this.step,
    required this.title,
    required this.subtitle,
  });

  @override
  State<PatternListScreen> createState() => _PatternListScreenState();
}

class _PatternListScreenState extends State<PatternListScreen> {
  _PatternFilter _filter = _PatternFilter.all;
  String _pllGroupFilter = 'All';

  bool get _showFixFilters =>
      widget.step == PatternStep.firstLayer ||
      widget.step == PatternStep.secondLayer;

  bool get _showPllFilters => widget.step == PatternStep.thirdLayerPll;

  @override
  Widget build(BuildContext context) {
    final all = PatternsData.byStep(widget.step);
    final List<CubePattern> patterns;
    if (_showFixFilters) {
      patterns = switch (_filter) {
        _PatternFilter.all => all,
        _PatternFilter.solve => all.where((p) => !p.isFix).toList(),
        _PatternFilter.fix => all.where((p) => p.isFix).toList(),
      };
    } else if (_showPllFilters && _pllGroupFilter != 'All') {
      patterns = all.where((p) => p.pllGroup == _pllGroupFilter).toList();
    } else {
      patterns = all;
    }

    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: () =>
                NotationSheet.show(context, settings: widget.settings),
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: 'What do R, U, F mean?',
          ),
          IconButton(
            onPressed: () => SettingsSheet.show(context, widget.settings),
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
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
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondaryOf(context),
              ),
            ),
            if (_showFixFilters) ...[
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
            if (_showPllFilters) ...[
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final group in const [
                      'All',
                      'Edges Only',
                      'Adjacent Corner Swap',
                      'Diagonal Corner Swap',
                    ]) ...[
                      _FilterPill(
                        label: group,
                        selected: _pllGroupFilter == group,
                        onTap: () => setState(() => _pllGroupFilter = group),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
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
                    settings: widget.settings,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PatternDetailScreen(
                            pattern: pattern,
                            settings: widget.settings,
                          ),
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
      },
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
      backgroundColor: AppTheme.cardOf(context),
      side: BorderSide(
        color: selected ? activeColor : AppTheme.borderOf(context),
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? activeColor : AppTheme.textSecondaryOf(context),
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
  final AppSettings settings;
  final VoidCallback onTap;

  const _PatternGridCard({
    required this.pattern,
    required this.settings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final moveCount = pattern.moves.length;
    final moveLabel = moveCount == 1 ? '1 move' : '$moveCount moves';
    final border = AppTheme.borderOf(context);
    final displayName = settings.adaptColorText(pattern.name);

    return Material(
      color: AppTheme.cardOf(context),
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
                  : border,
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
                  child: settings.use3dView
                      ? Cube3dWidget(
                          pattern: pattern,
                          settings: settings,
                          size: 102,
                        )
                      : pattern.isFrontView
                          ? FrontFacePatternWidget(
                              pattern: pattern,
                              settings: settings,
                              size: 102,
                            )
                          : TopLayerPatternWidget(
                              pattern: pattern,
                              settings: settings,
                              size: 102,
                            ),
                ),
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  Text(
                    displayName,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.elevatedOf(context),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: border),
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
