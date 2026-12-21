import 'package:flutter/material.dart';
import '../data/patterns_data.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';
import '../widgets/notation_sheet.dart';
import '../widgets/top_layer_pattern.dart';
import 'pattern_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openStep(
    BuildContext context, {
    required PatternStep step,
    required String title,
    required String subtitle,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PatternListScreen(
          step: step,
          title: title,
          subtitle: subtitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crossPreview = PatternsData.byStep(PatternStep.yellowCross)[1];
    final ollPreview = PatternsData.byStep(PatternStep.oll)[0];
    final pllPreview = PatternsData.byStep(PatternStep.pll)[0];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rubics ni Ben'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => NotationSheet.show(context),
              icon: const Icon(Icons.help_outline_rounded, size: 18),
              label: const Text('What do R, U, F mean?'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.accent,
                backgroundColor: AppTheme.accent.withValues(alpha: 0.12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Match your top layer pattern to finish your cube.',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Keep the yellow center on top and follow the 3 steps below in order. Everything works offline.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _StepCard(
            stepNumber: '1',
            title: 'Make the Yellow Cross',
            badge: 'Beginner Setup',
            description: 'Turn the top edges yellow to form a plus (+) shape.',
            previewPattern: crossPreview,
            onTap: () => _openStep(
              context,
              step: PatternStep.yellowCross,
              title: 'Step 1: Yellow Cross',
              subtitle: 'Pick the yellow shape you see on top right now.',
            ),
          ),
          const SizedBox(height: 12),
          _StepCard(
            stepNumber: '2',
            title: 'Turn Top All Yellow',
            badge: 'OLL — 7 Patterns',
            description: 'Make every single sticker on the top face yellow.',
            previewPattern: ollPreview,
            onTap: () => _openStep(
              context,
              step: PatternStep.oll,
              title: 'Step 2: All Yellow Top',
              subtitle: 'Match your top pattern after the yellow cross is done.',
            ),
          ),
          const SizedBox(height: 12),
          _StepCard(
            stepNumber: '3',
            title: 'Match Side Colors & Finish',
            badge: 'PLL — 6 Patterns',
            description: 'Line up the side stickers around the top layer to solve.',
            previewPattern: pllPreview,
            onTap: () => _openStep(
              context,
              step: PatternStep.pll,
              title: 'Step 3: Finish Sides',
              subtitle: 'Match the side-color pattern to complete the cube.',
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String badge;
  final String description;
  final CubePattern previewPattern;
  final VoidCallback onTap;

  const _StepCard({
    required this.stepNumber,
    required this.title,
    required this.badge,
    required this.description,
    required this.previewPattern,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              TopLayerPatternCard(
                pattern: previewPattern,
                size: 72,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'STEP $stepNumber',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.cardElevated,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Text(
                              badge,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
