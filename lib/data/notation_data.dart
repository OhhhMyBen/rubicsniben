import '../models/move_explanation.dart';

class NotationData {
  static const List<MoveExplanation> legendMoves = [
    MoveExplanation(
      move: 'R',
      shortTitle: 'Right side UP',
      plainEnglish: 'Turn the RIGHT side UP (away from you)',
    ),
    MoveExplanation(
      move: "R'",
      shortTitle: 'Right side DOWN',
      plainEnglish: 'Turn the RIGHT side DOWN (toward you)',
    ),
    MoveExplanation(
      move: 'R2',
      shortTitle: 'Right side 180°',
      plainEnglish: 'Turn the RIGHT side twice (180°)',
    ),
    MoveExplanation(
      move: 'L',
      shortTitle: 'Left side DOWN',
      plainEnglish: 'Turn the LEFT side DOWN (toward you)',
    ),
    MoveExplanation(
      move: "L'",
      shortTitle: 'Left side UP',
      plainEnglish: 'Turn the LEFT side UP (away from you)',
    ),
    MoveExplanation(
      move: 'U',
      shortTitle: 'Top layer LEFT',
      plainEnglish: 'Turn the TOP layer LEFT (clockwise)',
    ),
    MoveExplanation(
      move: "U'",
      shortTitle: 'Top layer RIGHT',
      plainEnglish: 'Turn the TOP layer RIGHT (counter-clockwise)',
    ),
    MoveExplanation(
      move: 'U2',
      shortTitle: 'Top layer 180°',
      plainEnglish: 'Turn the TOP layer twice (180°)',
    ),
    MoveExplanation(
      move: 'F',
      shortTitle: 'Front face RIGHT',
      plainEnglish: 'Turn the FRONT face RIGHT (clockwise)',
    ),
    MoveExplanation(
      move: "F'",
      shortTitle: 'Front face LEFT',
      plainEnglish: 'Turn the FRONT face LEFT (counter-clockwise)',
    ),
    MoveExplanation(
      move: 'F2',
      shortTitle: 'Front face 180°',
      plainEnglish: 'Turn the FRONT face twice (180°)',
    ),
    MoveExplanation(
      move: 'D',
      shortTitle: 'Bottom layer RIGHT',
      plainEnglish: 'Turn the BOTTOM layer RIGHT',
    ),
    MoveExplanation(
      move: "D'",
      shortTitle: 'Bottom layer LEFT',
      plainEnglish: 'Turn the BOTTOM layer LEFT',
    ),
    MoveExplanation(
      move: 'r',
      shortTitle: 'Right 2 layers UP',
      plainEnglish: 'Turn the RIGHT + MIDDLE layers UP together',
    ),
    MoveExplanation(
      move: "r'",
      shortTitle: 'Right 2 layers DOWN',
      plainEnglish: 'Turn the RIGHT + MIDDLE layers DOWN together',
    ),
    MoveExplanation(
      move: 'M',
      shortTitle: 'Middle slice DOWN',
      plainEnglish: 'Turn the vertical MIDDLE slice DOWN (toward you)',
    ),
    MoveExplanation(
      move: "M'",
      shortTitle: 'Middle slice UP',
      plainEnglish: 'Turn the vertical MIDDLE slice UP (away from you)',
    ),
    MoveExplanation(
      move: 'M2',
      shortTitle: 'Middle slice 180°',
      plainEnglish: 'Turn the vertical MIDDLE slice twice (180°)',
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
          plainEnglish: 'Perform the $move turn',
        );
  }
}
