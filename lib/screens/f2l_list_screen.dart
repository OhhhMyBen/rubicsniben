import 'package:flutter/material.dart';
import '../data/f2l_data.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';
import '../widgets/f2l_cube_3d.dart';
import '../widgets/notation_sheet.dart';
import '../widgets/settings_sheet.dart';
import 'pattern_detail_screen.dart';

class F2lListScreen extends StatefulWidget {
  final AppSettings settings;

  const F2lListScreen({
    super.key,
    required this.settings,
  });

  @override
  State<F2lListScreen> createState() => _F2lListScreenState();
}

class _F2lListScreenState extends State<F2lListScreen> {
  String _selectedGroup = 'All';

  @override
  Widget build(BuildContext context) {
    final cases = F2lData.byGroup(_selectedGroup);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);
    final border = AppTheme.borderOf(context);
    final cardColor = AppTheme.cardOf(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('F2L — 41 Cases (3D)'),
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
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CubeSkills F2L by Feliks Zemdegs & Andy Klise. Target slot is Front-Right.',
              style: TextStyle(fontSize: 13, color: textSecondary),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: F2lData.groups.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final group = F2lData.groups[index];
                  final selected = _selectedGroup == group;
                  return ChoiceChip(
                    label: Text(group),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedGroup = group),
                    selectedColor: AppTheme.accent.withValues(alpha: 0.2),
                    backgroundColor: cardColor,
                    side: BorderSide(
                      color: selected ? AppTheme.accent : border,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 13,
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
            const SizedBox(height: 14),
            Expanded(
              child: GridView.builder(
                itemCount: cases.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final pattern = cases[index];
                  return _F2lGridCard(
                    pattern: pattern,
                    settings: widget.settings,
                    textPrimary: textPrimary,
                    border: border,
                    cardColor: cardColor,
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
  }
}

class _F2lGridCard extends StatelessWidget {
  final CubePattern pattern;
  final AppSettings settings;
  final Color textPrimary;
  final Color border;
  final Color cardColor;
  final VoidCallback onTap;

  const _F2lGridCard({
    required this.pattern,
    required this.settings,
    required this.textPrimary,
    required this.border,
    required this.cardColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final moveCount = pattern.moves.length;
    final moveLabel = '$moveCount moves';

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '3D',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.accent,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: F2lCube3dWidget(
                    pattern: pattern,
                    settings: settings,
                    size: 104,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  Text(
                    settings.adaptColorText(pattern.name),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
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
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accent,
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
