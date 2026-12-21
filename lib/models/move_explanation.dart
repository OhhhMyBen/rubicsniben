import '../data/notation_data.dart';

class MoveExplanation {
  final String move;
  final String shortTitle;
  final String plainEnglish;

  const MoveExplanation({
    required this.move,
    required this.shortTitle,
    required this.plainEnglish,
  });

  static MoveExplanation describe(String move) {
    return NotationData.lookup(move);
  }
}
