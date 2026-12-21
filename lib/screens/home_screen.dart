import 'package:flutter/material.dart';
import '../data/patterns_data.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';
import '../widgets/front_face_pattern.dart';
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
    final step1Preview = PatternsData.byStep(PatternStep.firstLayer)[2];
    final step2Preview = PatternsData.byStep(PatternStep.secondLayer)[0];
    final step3Preview = PatternsData.byStep(PatternStep.thirdLayerOll)[3];
    final step4Preview = PatternsData.byStep(PatternStep.thirdLayerPll)[0];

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
                  'Solve your 3x3 cube step by step.',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Follow Steps 1 to 4 in order. Includes simple fixes if a piece gets stuck or flipped. Everything works 100% offline.',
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
            title: '1st Layer — White Cross & Corners',
            badge: '6 Cards • + Fixes',
            description:
                'Build the white cross on the bottom and slot the 4 white corners.',
            previewPattern: step1Preview,
            onTap: () => _openStep(
              context,
              step: PatternStep.firstLayer,
              title: 'Step 1: 1st Layer',
              subtitle:
                  'Keep White on the bottom. Match your piece or pick a Fix card.',
            ),
          ),
          const SizedBox(height: 12),
          _StepCard(
            stepNumber: '2',
            title: '2nd Layer — Middle Row Edges',
            badge: '3 Cards • + Fixes',
            description:
                'Slide middle-row edges left or right without breaking the 1st layer.',
            previewPattern: step2Preview,
            onTap: () => _openStep(
              context,
              step: PatternStep.secondLayer,
              title: 'Step 2: 2nd Layer',
              subtitle:
                  'Keep White on the bottom. Send top edges to the left or right slot.',
            ),
          ),
          const SizedBox(height: 12),
          _StepCard(
            stepNumber: '3',
            title: '3rd Layer — Make Top All Yellow',
            badge: 'Cross + 7 OLL',
            description:
                'Form the yellow cross, then turn the entire top face yellow.',
            previewPattern: step3Preview,
            onTap: () => _openStep(
              context,
              step: PatternStep.thirdLayerOll,
              title: 'Step 3: All Yellow Top',
              subtitle:
                  'First make the yellow cross, then match one of the 7 OLL patterns.',
            ),
          ),
          const SizedBox(height: 12),
          _StepCard(
            stepNumber: '4',
            title: '3rd Layer — Match Sides & Finish',
            badge: '6 PLL Patterns',
            description:
                'Line up the side colors around the top layer to finish the cube.',
            previewPattern: step4Preview,
            onTap: () => _openStep(
              context,
              step: PatternStep.thirdLayerPll,
              title: 'Step 4: Finish Sides',
              subtitle:
                  'Match the side-color pattern to complete the cube.',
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
              previewPattern.isFrontView
                  ? FrontFacePatternWidget(
                      pattern: previewPattern,
                      size: 72,
                    )
                  : TopLayerPatternWidget(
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
                        fontSize: 16,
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
