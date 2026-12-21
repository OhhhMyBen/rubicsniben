/// Standard Singmaster notation moves for a 3x3 Rubik's Cube.
enum CubeFace { u, d, l, r, f, b }

class CubeMove {
  final CubeFace face;
  final int quarterTurns; // 1 = 90Â° CW, -1 = 90Â° CCW, 2 = 180Â°
  final String stage;

  const CubeMove({
    required this.face,
    this.quarterTurns = 1,
    this.stage = 'Custom',
  });

  String get notation {
    final base = face.name.toUpperCase();
    if (quarterTurns == 2) return '${base}2';
    if (quarterTurns == -1) return "$base'";
    return base;
  }

  CubeMove get inverse => CubeMove(
        face: face,
        quarterTurns: quarterTurns == 2 ? 2 : -quarterTurns,
        stage: stage,
      );

  String get humanTitle {
    final faceName = switch (face) {
      CubeFace.u => 'Top',
      CubeFace.d => 'Bottom',
      CubeFace.l => 'Left',
      CubeFace.r => 'Right',
      CubeFace.f => 'Front',
      CubeFace.b => 'Back',
    };
    if (quarterTurns == 2) return '$faceName 180Â°';
    if (quarterTurns == -1) return '$faceName Counter-Clockwise';
    return '$faceName Clockwise';
  }

  String get hint {
    final faceName = switch (face) {
      CubeFace.u => 'Top face',
      CubeFace.d => 'Bottom face',
      CubeFace.l => 'Left face',
      CubeFace.r => 'Right face',
      CubeFace.f => 'Front face',
      CubeFace.b => 'Back face',
    };
    if (quarterTurns == 2) return 'Flip the $faceName 180Â°.';
    if (quarterTurns == -1) return 'Turn the $faceName 90Â° counter-clockwise.';
    return 'Turn the $faceName 90Â° clockwise.';
  }

  static CubeMove parse(String token, {String stage = 'Custom'}) {
    final f = CubeFace.values.firstWhere(
      (e) => e.name.toUpperCase() == token[0].toUpperCase(),
    );
    final turns = token.endsWith('2')
        ? 2
        : token.endsWith("'")
            ? -1
            : 1;
    return CubeMove(face: f, quarterTurns: turns, stage: stage);
  }
}
