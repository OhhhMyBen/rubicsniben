import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  static const _stages = [
    (
      '1. White Cross',
      "F' U L' U'",
      'Match four white edge stickers with their matching side centers.',
    ),
    (
      '2. First Layer Corners',
      "R U R' U'",
      'Repeat the Right Trigger until the white corner drops into place.',
    ),
    (
      '3. Middle Layer Edges',
      "U R U' R' U' F' U F",
      'Insert a top edge into the right-middle slot cleanly.',
    ),
    (
      '4. Yellow Cross',
      "F R U R' U' F'",
      'Turn dot, L-shape, or line patterns into a full yellow cross.',
    ),
    (
      '5. Final Layer (Sune)',
      "R U R' U R U2 R'",
      'Orient and permute the last layer to complete the solve.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Notation Legend',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            Expanded(child: _LegendTile(code: 'R / U / F', desc: '90Â° Clockwise')),
            SizedBox(width: 8),
            Expanded(child: _LegendTile(code: "R' / U' / F'", desc: '90Â° Counter')),
            SizedBox(width: 8),
            Expanded(child: _LegendTile(code: 'R2 / U2 / F2', desc: '180Â° Turn')),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Layer-by-Layer Guide',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ..._stages.map(
          (s) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.$1,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.darkCardElevated,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          s.$2,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(s.$3,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF94A3B8))),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendTile extends StatelessWidget {
  final String code;
  final String desc;
  const _LegendTile({required this.code, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          children: [
            Text(code,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: AppTheme.primaryLight)),
            const SizedBox(height: 4),
            Text(desc, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
