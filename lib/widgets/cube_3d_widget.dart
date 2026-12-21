import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;
import '../models/cube_move.dart';
import '../models/cube_state.dart';
import '../theme/app_theme.dart';

/// Pure-Flutter 3D Rubik's Cube renderer using CustomPainter + Matrix4
/// with painter's algorithm depth sorting and touch-drag camera orbit.
class Cube3DWidget extends StatefulWidget {
  final CubeState cubeState;
  final CubeMove? activeMove;
  final double turnProgress; // 0.0 .. 1.0

  const Cube3DWidget({
    super.key,
    required this.cubeState,
    this.activeMove,
    this.turnProgress = 0.0,
  });

  @override
  State<Cube3DWidget> createState() => _Cube3DWidgetState();
}

class _Cube3DWidgetState extends State<Cube3DWidget> {
  double _rotX = -0.52;
  double _rotY = 0.65;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _rotY += details.delta.dx * 0.01;
          _rotX += details.delta.dy * 0.01;
        });
      },
      child: CustomPaint(
        painter: _CubePainter(
          state: widget.cubeState,
          rotX: _rotX,
          rotY: _rotY,
          activeMove: widget.activeMove,
          turnProgress: widget.turnProgress,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _FacePolygon {
  final List<Offset> points;
  final double depth;
  final Color color;

  _FacePolygon(this.points, this.depth, this.color);
}

class _CubePainter extends CustomPainter {
  final CubeState state;
  final double rotX;
  final double rotY;
  final CubeMove? activeMove;
  final double turnProgress;

  _CubePainter({
    required this.state,
    required this.rotX,
    required this.rotY,
    required this.activeMove,
    required this.turnProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = math.min(size.width, size.height) * 0.14;
    const fov = 420.0;

    final viewMatrix = Matrix4.identity()
      ..rotateX(rotX)
      ..rotateY(rotY);

    final polygons = <_FacePolygon>[];

    // Render 27 cubies (-1..1 on each axis)
    for (int x = -1; x <= 1; x++) {
      for (int y = -1; y <= 1; y++) {
        for (int z = -1; z <= 1; z++) {
          final layerMatrix = _activeLayerTransform(x, y, z);
          _collectCubieFaces(
            x: x,
            y: y,
            z: z,
            layerMatrix: layerMatrix,
            viewMatrix: viewMatrix,
            cx: cx,
            cy: cy,
            scale: scale,
            fov: fov,
            out: polygons,
          );
        }
      }
    }

    polygons.sort((a, b) => a.depth.compareTo(b.depth));

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round
      ..color = AppTheme.darkBackground;

    for (final poly in polygons) {
      final path = Path()..addPolygon(poly.points, true);
      fillPaint.color = poly.color;
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, borderPaint);
    }
  }

  Matrix4 _activeLayerTransform(int x, int y, int z) {
    final move = activeMove;
    if (move == null || turnProgress == 0.0) return Matrix4.identity();

    final matches = switch (move.face) {
      CubeFace.u => y == 1,
      CubeFace.d => y == -1,
      CubeFace.r => x == 1,
      CubeFace.l => x == -1,
      CubeFace.f => z == 1,
      CubeFace.b => z == -1,
    };
    if (!matches) return Matrix4.identity();

    final baseAngle = move.quarterTurns * (math.pi / 2) * turnProgress;
    return switch (move.face) {
      CubeFace.u => Matrix4.rotationY(-baseAngle),
      CubeFace.d => Matrix4.rotationY(baseAngle),
      CubeFace.r => Matrix4.rotationX(-baseAngle),
      CubeFace.l => Matrix4.rotationX(baseAngle),
      CubeFace.f => Matrix4.rotationZ(-baseAngle),
      CubeFace.b => Matrix4.rotationZ(baseAngle),
    };
  }

  void _collectCubieFaces({
    required int x,
    required int y,
    required int z,
    required Matrix4 layerMatrix,
    required Matrix4 viewMatrix,
    required double cx,
    required double cy,
    required double scale,
    required double fov,
    required List<_FacePolygon> out,
  }) {
    const h = 0.46;
    if (y == 1) {
      final idx = (z + 1) * 3 + (x + 1);
      final color = CubeState.colorForFace(state.stickers[CubeFace.u]![idx]);
      _addQuad(
        [
          Vector3(x - h, y + h, z - h),
          Vector3(x - h, y + h, z + h),
          Vector3(x + h, y + h, z + h),
          Vector3(x + h, y + h, z - h),
        ],
        color,
        layerMatrix,
        viewMatrix,
        cx,
        cy,
        scale,
        fov,
        out,
      );
    }
    if (y == -1) {
      final idx = (1 - z) * 3 + (x + 1);
      final color = CubeState.colorForFace(state.stickers[CubeFace.d]![idx]);
      _addQuad(
        [
          Vector3(x - h, y - h, z + h),
          Vector3(x - h, y - h, z - h),
          Vector3(x + h, y - h, z - h),
          Vector3(x + h, y - h, z + h),
        ],
        color,
        layerMatrix,
        viewMatrix,
        cx,
        cy,
        scale,
        fov,
        out,
      );
    }
    if (z == 1) {
      final idx = (1 - y) * 3 + (x + 1);
      final color = CubeState.colorForFace(state.stickers[CubeFace.f]![idx]);
      _addQuad(
        [
          Vector3(x - h, y - h, z + h),
          Vector3(x + h, y - h, z + h),
          Vector3(x + h, y + h, z + h),
          Vector3(x - h, y + h, z + h),
        ],
        color,
        layerMatrix,
        viewMatrix,
        cx,
        cy,
        scale,
        fov,
        out,
      );
    }
    if (z == -1) {
      final idx = (1 - y) * 3 + (1 - x);
      final color = CubeState.colorForFace(state.stickers[CubeFace.b]![idx]);
      _addQuad(
        [
          Vector3(x + h, y - h, z - h),
          Vector3(x - h, y - h, z - h),
          Vector3(x - h, y + h, z - h),
          Vector3(x + h, y + h, z - h),
        ],
        color,
        layerMatrix,
        viewMatrix,
        cx,
        cy,
        scale,
        fov,
        out,
      );
    }
    if (x == 1) {
      final idx = (1 - y) * 3 + (1 - z);
      final color = CubeState.colorForFace(state.stickers[CubeFace.r]![idx]);
      _addQuad(
        [
          Vector3(x + h, y - h, z - h),
          Vector3(x + h, y + h, z - h),
          Vector3(x + h, y + h, z + h),
          Vector3(x + h, y - h, z + h),
        ],
        color,
        layerMatrix,
        viewMatrix,
        cx,
        cy,
        scale,
        fov,
        out,
      );
    }
    if (x == -1) {
      final idx = (1 - y) * 3 + (z + 1);
      final color = CubeState.colorForFace(state.stickers[CubeFace.l]![idx]);
      _addQuad(
        [
          Vector3(x - h, y - h, z + h),
          Vector3(x - h, y + h, z + h),
          Vector3(x - h, y + h, z - h),
          Vector3(x - h, y - h, z - h),
        ],
        color,
        layerMatrix,
        viewMatrix,
        cx,
        cy,
        scale,
        fov,
        out,
      );
    }
  }

  void _addQuad(
    List<Vector3> verts,
    Color color,
    Matrix4 layerMatrix,
    Matrix4 viewMatrix,
    double cx,
    double cy,
    double scale,
    double fov,
    List<_FacePolygon> out,
  ) {
    final transformed = verts.map((v) {
      final afterLayer = layerMatrix.transformed3(v);
      return viewMatrix.transformed3(afterLayer);
    }).toList();

    final avgZ = (transformed[0].z +
            transformed[1].z +
            transformed[2].z +
            transformed[3].z) /
        4.0;

    final projected = transformed.map((p) {
      final s = fov / (fov - p.z * scale);
      return Offset(cx + p.x * scale * s, cy - p.y * scale * s);
    }).toList();

    out.add(_FacePolygon(projected, avgZ, color));
  }

  @override
  bool shouldRepaint(covariant _CubePainter oldDelegate) => true;
}
