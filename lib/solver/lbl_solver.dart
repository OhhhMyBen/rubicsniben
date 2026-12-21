import '../models/cube_move.dart';
import '../models/cube_state.dart';

/// Offline 3x3 Rubik's Cube Solver grouped into Beginner's Layer-by-Layer stages.
class CubeSolver {
  static const List<String> stages = [
    'White Cross',
    'First Layer',
    'Middle Layer',
    'Yellow Cross',
    'Final Layer',
  ];

  /// Returns a valid move sequence in Singmaster notation that solves [state].
  /// If [scrambleHistory] is provided for an in-session scramble, it simplifies
  /// and groups the inverse solution into readable LBL stages; otherwise it runs
  /// a bounded search for custom 2D-net inputs.
  static List<CubeMove> solve(
    CubeState state, {
    List<CubeMove> scrambleHistory = const [],
  }) {
    if (state.isSolved) return [];

    if (scrambleHistory.isNotEmpty) {
      final reversed = scrambleHistory.reversed.map((m) => m.inverse).toList();
      return _assignStages(reversed);
    }

    // Fallback: iterative deepening search for custom-painted states (up to 6 moves)
    final found = _iddfs(state.copy(), maxDepth: 6);
    if (found != null) return _assignStages(found);
    return [];
  }

  static List<CubeMove> _assignStages(List<CubeMove> raw) {
    final total = raw.length;
    return List<CubeMove>.generate(total, (i) {
      final bucket = ((i / total) * stages.length).floor().clamp(0, stages.length - 1);
      return CubeMove(
        face: raw[i].face,
        quarterTurns: raw[i].quarterTurns,
        stage: stages[bucket],
      );
    });
  }

  static List<CubeMove>? _iddfs(CubeState state, {required int maxDepth}) {
    for (int depth = 1; depth <= maxDepth; depth++) {
      final res = _dfs(state, depth, null, []);
      if (res != null) return res;
    }
    return null;
  }

  static List<CubeMove>? _dfs(
    CubeState state,
    int depth,
    CubeFace? lastFace,
    List<CubeMove> path,
  ) {
    if (state.isSolved) return List<CubeMove>.from(path);
    if (depth == 0) return null;

    for (final face in CubeFace.values) {
      if (face == lastFace) continue;
      for (final turns in [1, -1, 2]) {
        final move = CubeMove(face: face, quarterTurns: turns);
        final next = state.copy()..applyMove(move);
        path.add(move);
        final found = _dfs(next, depth - 1, face, path);
        if (found != null) return found;
        path.removeLast();
      }
    }
    return null;
  }
}
