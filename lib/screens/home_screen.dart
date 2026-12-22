import 'package:flutter/material.dart';
import '../data/f2l_data.dart';
import '../data/patterns_data.dart';
import '../models/app_settings.dart';
import '../models/cube_pattern.dart';
import '../theme/app_theme.dart';
import '../widgets/f2l_cube_3d.dart';
import '../widgets/front_face_pattern.dart';
import '../widgets/notation_sheet.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/top_layer_pattern.dart';
import 'dictionary_screen.dart';
import 'f2l_list_screen.dart';
import 'move_dictionary_screen.dart';
import 'pattern_list_screen.dart';
import 'timer_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppSettings settings;

  const HomeScreen({super.key, required this.settings});

  void _openStep(
    BuildContext context, {
    required PatternStep step,
    required String title,
    required String subtitle,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PatternListScreen(
          settings: settings,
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

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final baseLabel = settings.baseColor.label;
        final topLabel = settings.baseColor.oppositeLabel;
        final textPrimary = AppTheme.textPrimaryOf(context);
        final textSecondary = AppTheme.textSecondaryOf(context);
        final border = AppTheme.borderOf(context);
        final cardColor = AppTheme.cardOf(context);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/logo.jpeg',
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('本'),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: () => NotationSheet.show(context, settings: settings),
                icon: const Icon(Icons.help_outline_rounded, size: 18),
                label: const Text('R, U, F?'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.accent,
                  backgroundColor: AppTheme.accent.withValues(alpha: 0.12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TimerScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.timer_outlined),
                tooltip: 'Cube Timer',
              ),
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DictionaryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book_rounded),
                tooltip: 'Cubing Dictionary',
              ),
              IconButton(
                onPressed: () => SettingsSheet.show(context, settings),
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Settings',
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Solve your 3x3 cube step by step.',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Base color: $baseLabel on bottom ($topLabel on top). Follow Steps 1 to 4 in order — 100% offline.',
                      style: TextStyle(
                        fontSize: 13,
                        color: textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () => SettingsSheet.show(context, settings),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.bgOf(context),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: settings.baseColor.color,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(color: border),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Base: $baseLabel  •  Tap to change theme or base',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _StepCard(
                stepNumber: '1',
                title: '1st Layer — $baseLabel Cross & Corners',
                badge: '6 Cards • + Fixes',
                description:
                    'Build the ${baseLabel.toLowerCase()} cross on the bottom and slot the 4 corners.',
                previewPattern: step1Preview,
                settings: settings,
                onTap: () => _openStep(
                  context,
                  step: PatternStep.firstLayer,
                  title: 'Step 1: 1st Layer',
                  subtitle:
                      'Keep $baseLabel on the bottom. Match your piece or pick a Fix card.',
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
                settings: settings,
                onTap: () => _openStep(
                  context,
                  step: PatternStep.secondLayer,
                  title: 'Step 2: 2nd Layer',
                  subtitle:
                      'Keep $baseLabel on the bottom. Send top edges to the left or right slot.',
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => F2lListScreen(settings: settings),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.accent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        F2lCube3dWidget(
                          pattern: F2lData.allCases[0],
                          settings: settings,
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
                                    child: const Text(
                                      'F2L • 3D',
                                      style: TextStyle(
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
                                        color: AppTheme.elevatedOf(context),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: border),
                                      ),
                                      child: Text(
                                        '41 CubeSkills Cases',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'F2L — First Two Layers (3D)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Solve corner + edge pairs together with 3D isometric views.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _StepCard(
                stepNumber: '3',
                title: '3rd Layer — Make Top All $topLabel',
                badge: 'Cross + 7 OLL',
                description:
                    'Form the ${topLabel.toLowerCase()} cross, then turn the entire top face ${topLabel.toLowerCase()}.',
                previewPattern: step3Preview,
                settings: settings,
                onTap: () => _openStep(
                  context,
                  step: PatternStep.thirdLayerOll,
                  title: 'Step 3: All $topLabel Top',
                  subtitle:
                      'First make the ${topLabel.toLowerCase()} cross, then match one of the 7 OLL patterns.',
                ),
              ),
              const SizedBox(height: 12),
              _StepCard(
                stepNumber: '4',
                title: '3rd Layer — Match Sides & Finish',
                badge: '21 PLL Patterns',
                description:
                    'Line up the side colors around the top layer to finish the cube.',
                previewPattern: step4Preview,
                settings: settings,
                onTap: () => _openStep(
                  context,
                  step: PatternStep.thirdLayerPll,
                  title: 'Step 4: Finish Sides',
                  subtitle:
                      'Match the side-color pattern to complete the cube.',
                ),
              ),
              const SizedBox(height: 18),
              Material(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TimerScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.accent.withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Icon(
                            Icons.timer_outlined,
                            color: AppTheme.accent,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cube Timer (Landscape)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Hold & release to start, tap anywhere to stop, hide time & track averages.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            MoveDictionaryScreen(settings: settings),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.accent.withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Icon(
                            Icons.threed_rotation_rounded,
                            color: AppTheme.accent,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Move Dictionary (3D)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Search any move (like M, R\', U2) & watch a smooth 3D turn.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DictionaryScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.accent.withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: AppTheme.accent,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cubing Dictionary',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Learn what OLL, PLL, CFOP, F2L, AUF, Headlights & more mean.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StepCard extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String badge;
  final String description;
  final CubePattern previewPattern;
  final AppSettings settings;
  final VoidCallback onTap;

  const _StepCard({
    required this.stepNumber,
    required this.title,
    required this.badge,
    required this.description,
    required this.previewPattern,
    required this.settings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);
    final border = AppTheme.borderOf(context);

    return Material(
      color: AppTheme.cardOf(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              settings.use3dView
                  ? Cube3dWidget(
                      pattern: previewPattern,
                      settings: settings,
                      size: 72,
                    )
                  : previewPattern.isFrontView
                      ? FrontFacePatternWidget(
                          pattern: previewPattern,
                          settings: settings,
                          size: 72,
                        )
                      : TopLayerPatternWidget(
                          pattern: previewPattern,
                          settings: settings,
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
                              color: AppTheme.elevatedOf(context),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: border),
                            ),
                            child: Text(
                              badge,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
