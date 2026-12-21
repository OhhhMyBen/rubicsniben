import 'package:flutter/material.dart';
import '../models/cube_move.dart';
import '../models/cube_state.dart';
import '../theme/app_theme.dart';
import 'input_cube_screen.dart';
import 'learn_screen.dart';
import 'solver_screen.dart';

class HomeShell extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const HomeShell({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  final CubeState _cubeState = CubeState.solved();
  final List<CubeMove> _scrambleHistory = [];
  double _defaultSpeed = 1.0;
  bool _hapticsEnabled = true;

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Solver Settings',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Default Turn Speed'),
                      Text('${_defaultSpeed.toStringAsFixed(2)}x'),
                    ],
                  ),
                  Slider(
                    value: _defaultSpeed,
                    min: 0.25,
                    max: 2.0,
                    divisions: 7,
                    onChanged: (v) {
                      setModalState(() => _defaultSpeed = v);
                      setState(() {});
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Dark Studio Theme'),
                    value: widget.isDarkMode,
                    onChanged: (v) {
                      widget.onThemeChanged(v);
                      setModalState(() {});
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Haptic Feedback'),
                    value: _hapticsEnabled,
                    onChanged: (v) {
                      setModalState(() => _hapticsEnabled = v);
                      setState(() {});
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rubics ni Ben',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          SolverScreen(
            cubeState: _cubeState,
            scrambleHistory: _scrambleHistory,
            defaultSpeed: _defaultSpeed,
            hapticsEnabled: _hapticsEnabled,
            onOpenSettings: _openSettings,
            onStateChanged: () => setState(() {}),
          ),
          InputCubeScreen(
            cubeState: _cubeState,
            onApplied: () => setState(() => _tabIndex = 0),
          ),
          const LearnScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        backgroundColor: AppTheme.darkCard,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.view_in_ar_outlined),
            selectedIcon: Icon(Icons.view_in_ar),
            label: 'Solve',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Input',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Learn',
          ),
        ],
      ),
    );
  }
}
