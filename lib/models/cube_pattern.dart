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

class SwapArrow {
  /// Source sticker index (0..8) on the 3x3 top grid.
  final int from;

  /// Target sticker index (0..8) on the 3x3 top grid.
  final int to;

  const SwapArrow(this.from, this.to);
}

class CubePattern {
  final String id;
  final String name;
  final String subtitle;
  final PatternStep step;
  final bool isFrontView;
  final bool is3dF2l;
  final bool isFix;
  final String? pllGroup;
  final String? f2lGroup;
  final String? altAlgorithm;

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

  /// 9 stickers for the Right face in 3D F2L isometric view.
  final List<Color> rightGrid;

  final List<String> moves;
  final String holdTip;
  final String topLabel;
  final String frontLabel;
  final String orientationTip;
  final Color topFaceColor;
  final Color frontFaceColor;
  final String? swapHint;
  final FrontMoveIndicator? frontIndicator;
  final List<SwapArrow> swapArrows;

  const CubePattern({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.step,
    this.isFrontView = false,
    this.is3dF2l = false,
    this.isFix = false,
    this.pllGroup,
    this.f2lGroup,
    this.altAlgorithm,
    required this.topGrid,
    required this.topStrip,
    this.bottomStrip = const [],
    this.leftStrip = const [],
    this.rightStrip = const [],
    this.rightGrid = const [],
    required this.moves,
    required this.holdTip,
    required this.topLabel,
    required this.frontLabel,
    required this.orientationTip,
    required this.topFaceColor,
    required this.frontFaceColor,
    this.swapHint,
    this.frontIndicator,
    this.swapArrows = const [],
  });

  String get formula => moves.join(' ');
}
