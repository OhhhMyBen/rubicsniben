import '../models/move_explanation.dart';

class NotationData {
  static const List<MoveExplanation> legendMoves = [
    MoveExplanation(
      move: 'R',
      shortTitle: 'Right side UP',
      plainEnglish: 'R — Turn the RIGHT side UP (away from you)',
    ),
    MoveExplanation(
      move: "R'",
      shortTitle: 'Right side DOWN',
      plainEnglish: "R' — Turn the RIGHT side DOWN (toward you)",
    ),
    MoveExplanation(
      move: 'R2',
      shortTitle: 'Right side 180°',
      plainEnglish: 'R2 — Turn the RIGHT side twice (half-turn 180°)',
    ),
    MoveExplanation(
      move: 'L',
      shortTitle: 'Left side DOWN',
      plainEnglish: 'L — Turn the LEFT side DOWN (toward you)',
    ),
    MoveExplanation(
      move: "L'",
      shortTitle: 'Left side UP',
      plainEnglish: "L' — Turn the LEFT side UP (away from you)",
    ),
    MoveExplanation(
      move: 'U',
      shortTitle: 'Top layer LEFT',
      plainEnglish: 'U — Turn the TOP layer LEFT (clockwise from above)',
    ),
    MoveExplanation(
      move: "U'",
      shortTitle: 'Top layer RIGHT',
      plainEnglish: "U' — Turn the TOP layer RIGHT (counter-clockwise)",
    ),
    MoveExplanation(
      move: 'U2',
      shortTitle: 'Top layer 180°',
      plainEnglish: 'U2 — Turn the TOP layer twice (half-turn 180°)',
    ),
    MoveExplanation(
      move: 'F',
      shortTitle: 'Front face CLOCKWISE',
      plainEnglish: 'F — Turn the FRONT face clockwise (to the right)',
    ),
    MoveExplanation(
      move: "F'",
      shortTitle: 'Front face COUNTER-CW',
      plainEnglish: "F' — Turn the FRONT face counter-clockwise (to the left)",
    ),
    MoveExplanation(
      move: 'F2',
      shortTitle: 'Front face 180°',
      plainEnglish: 'F2 — Turn the FRONT face twice (half-turn 180°)',
    ),
    MoveExplanation(
      move: 'D',
      shortTitle: 'Bottom layer RIGHT',
      plainEnglish: 'D — Turn the BOTTOM layer to the right',
    ),
    MoveExplanation(
      move: "D'",
      shortTitle: 'Bottom layer LEFT',
      plainEnglish: "D' — Turn the BOTTOM layer to the left",
    ),
    MoveExplanation(
      move: 'r',
      shortTitle: 'Right 2 layers UP',
      plainEnglish: 'r — Turn the RIGHT + MIDDLE layers UP together',
    ),
    MoveExplanation(
      move: "r'",
      shortTitle: 'Right 2 layers DOWN',
      plainEnglish: "r' — Turn the RIGHT + MIDDLE layers DOWN together",
    ),
    MoveExplanation(
      move: 'M2',
      shortTitle: 'Middle slice 180°',
      plainEnglish: 'M2 — Turn the vertical MIDDLE slice twice (180°)',
    ),
    MoveExplanation(
      move: "M'",
      shortTitle: 'Middle slice UP',
      plainEnglish: "M' — Turn the vertical MIDDLE slice UP (away from you)",
    ),
  ];

  static final Map<String, MoveExplanation> _byMove = {
    for (final item in legendMoves) item.move: item,
  };

  static MoveExplanation lookup(String move) {
    return _byMove[move] ??
        MoveExplanation(
          move: move,
          shortTitle: 'Turn $move',
          plainEnglish: '$move — Perform the $move turn',
        );
  }
}
