import 'package:flutter/material.dart';

enum PatternStep {
  firstLayer,
  secondLayer,
  thirdLayerOll,
  thirdLayerPll,
}

enum FrontMoveIndicator {
  downToSlot,
  cornerRight,
  cornerFront,
  cornerUp,
  edgeRight,
  edgeLeft,
  fixPopOut,
  fixFlipEdge,
}

class CubePattern {
  final String id;
  final String name;
  final String subtitle;
  final PatternStep step;
  final bool isFrontView;
  final bool isFix;

  /// 9 stickers in row-major order (top-left to bottom-right).
  /// For top-down view: top face. For front view: front face.
  final List<Color> topGrid;

  /// 3 stickers along the top/back edge.
  /// For front view: the front-facing stickers of the top layer strip.
  final List<Color> topStrip;

  /// 3 stickers along the bottom/front edge (unused on front view).
  final List<Color> bottomStrip;

  /// 3 stickers along the left edge (unused on front view).
  final List<Color> leftStrip;

  /// 3 stickers along the right edge (unused on front view).
  final List<Color> rightStrip;

  final List<String> moves;
  final String holdTip;
  final String topLabel;
  final String frontLabel;
  final String orientationTip;
  final Color topFaceColor;
  final Color frontFaceColor;
  final String? swapHint;
  final FrontMoveIndicator? frontIndicator;

  const CubePattern({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.step,
    this.isFrontView = false,
    this.isFix = false,
    required this.topGrid,
    required this.topStrip,
    this.bottomStrip = const [],
    this.leftStrip = const [],
    this.rightStrip = const [],
    required this.moves,
    required this.holdTip,
    required this.topLabel,
    required this.frontLabel,
    required this.orientationTip,
    required this.topFaceColor,
    required this.frontFaceColor,
    this.swapHint,
    this.frontIndicator,
  });

  String get formula => moves.join(' ');
}
