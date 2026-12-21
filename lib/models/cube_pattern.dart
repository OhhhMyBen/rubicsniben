import 'package:flutter/material.dart';

enum PatternStep {
  yellowCross,
  oll,
  pll,
}

class CubePattern {
  final String id;
  final String name;
  final String subtitle;
  final PatternStep step;
  final List<Color> topGrid; // 9 stickers in row-major order (top-left to bottom-right)
  final List<Color> topStrip; // 3 back-edge stickers (left to right)
  final List<Color> bottomStrip; // 3 front-edge stickers (left to right)
  final List<Color> leftStrip; // 3 left-edge stickers (top to bottom)
  final List<Color> rightStrip; // 3 right-edge stickers (top to bottom)
  final List<String> moves;
  final String holdTip;
  final String? swapHint; // Optional plain-English note for PLL piece swaps

  const CubePattern({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.step,
    required this.topGrid,
    required this.topStrip,
    required this.bottomStrip,
    required this.leftStrip,
    required this.rightStrip,
    required this.moves,
    required this.holdTip,
    this.swapHint,
  });

  String get formula => moves.join(' ');
}
