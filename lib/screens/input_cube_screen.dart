import 'package:flutter/material.dart';
import '../models/cube_move.dart';
import '../models/cube_state.dart';
import '../theme/app_theme.dart';

class InputCubeScreen extends StatefulWidget {
  final CubeState cubeState;
  final VoidCallback onApplied;

  const InputCubeScreen({
    super.key,
    required this.cubeState,
    required this.onApplied,
  });

  @override
  State<InputCubeScreen> createState() => _InputCubeScreenState();
}

class _InputCubeScreenState extends State<InputCubeScreen> {
  CubeFace _selectedColor = CubeFace.u;

  Map<CubeFace, int> _colorCounts() {
    final counts = <CubeFace, int>{for (final f in CubeFace.values) f: 0};
    for (final list in widget.cubeState.stickers.values) {
      for (final s in list) {
        counts[s] = (counts[s] ?? 0) + 1;
      }
    }
    return counts;
  }

  Widget _buildFaceGrid(CubeFace face) {
    final stickers = widget.cubeState.stickers[face]!;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 9,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 3,
          mainAxisSpacing: 3,
        ),
        itemBuilder: (_, idx) {
          final isCenter = idx == 4;
          return GestureDetector(
            onTap: isCenter
                ? null
                : () {
                    setState(() {
                      widget.cubeState.stickers[face]![idx] = _selectedColor;
                    });
                  },
            child: Container(
              decoration: BoxDecoration(
                color: CubeState.colorForFace(stickers[idx]),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.cubeState.validate();
    final counts = _colorCounts();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                error == null ? Icons.check_circle : Icons.error_outline,
                color: error == null ? AppTheme.success : AppTheme.warning,
              ),
              title: Text(error == null ? 'Valid Cube State' : 'Check Sticker Counts'),
              subtitle: Text(error ?? '54 stickers â€¢ All 6 colors match 9/9'),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: GridView.count(
                  crossAxisCount: 4,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    const SizedBox.shrink(),
                    _buildFaceGrid(CubeFace.u),
                    const SizedBox.shrink(),
                    const SizedBox.shrink(),
                    _buildFaceGrid(CubeFace.l),
                    _buildFaceGrid(CubeFace.f),
                    _buildFaceGrid(CubeFace.r),
                    _buildFaceGrid(CubeFace.b),
                    const SizedBox.shrink(),
                    _buildFaceGrid(CubeFace.d),
                    const SizedBox.shrink(),
                    const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: CubeFace.values.map((f) {
              final selected = f == _selectedColor;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = f),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCardElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? AppTheme.primaryAccent : AppTheme.darkBorder,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: CubeState.colorForFace(f),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${counts[f]}/9', style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: error == null ? widget.onApplied : null,
              icon: const Icon(Icons.auto_fix_high),
              label: const Text('Apply & Solve Cube'),
            ),
          ),
        ],
      ),
    );
  }
}
