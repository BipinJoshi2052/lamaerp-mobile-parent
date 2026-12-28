// The drawing comes from the approved staff app prototype (first screen).
import 'package:flutter/material.dart';

import '../../core/widgets/cartoon_face.dart';

/// A teacher and three children in front of a blackboard.
class ClassroomScene extends StatelessWidget {
  final String semanticLabel;
  const ClassroomScene({super.key, required this.semanticLabel});

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: semanticLabel,
        child: AspectRatio(aspectRatio: 350 / 246, child: CustomPaint(painter: _ScenePainter())),
      );
}

class _ScenePainter extends CustomPainter {
  static const _wood = Color(0xFFEBA13A), _darkWood = Color(0xFFCB6A12), _blazer = Color(0xFF2F5D8C);

  @override
  bool shouldRepaint(_ScenePainter old) => false;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 350, size.height / 246);
    canvas.translate(0, -14);
    _board(canvas);
    _box(canvas, 4, 236, 342, 20, 10, const Color(0xFF09753E));
    _teacher(canvas);
    for (final (x, face, clothes) in const [
      (14.0, CartoonFace.boy, Color(0xFF2374CE)),
      (86.0, CartoonFace.girl, Color(0xFF8A55D0)),
      (158.0, CartoonFace.curlyBoy, Color(0xFF14908F)),
    ]) {
      canvas.save();
      canvas.translate(x, 152);
      canvas.clipRect(const Rect.fromLTWH(0, 0, 78, 75));
      canvas.scale(78 / 48);
      canvas.translate(0, -4);
      paintCartoonFace(canvas, face, clothes: clothes);
      canvas.restore();
    }
    // The desk and the books on it.
    _box(canvas, 8, 216, 232, 16, 6, _wood);
    _box(canvas, 22, 232, 10, 14, 0, _darkWood);
    _box(canvas, 216, 232, 10, 14, 0, _darkWood);
    canvas.save();
    canvas.translate(60, 208);
    canvas.rotate(-0.105);
    canvas.translate(-60, -208);
    _box(canvas, 40, 206, 36, 8, 2, const Color(0xFF2374CE));
    canvas.restore();
    _box(canvas, 150, 206, 40, 9, 2, const Color(0xFFC8324A));
  }

  void _board(Canvas canvas) {
    const chalk = Color(0xFFE1F4E9), leaf = Color(0xFF9BD8B5);
    _box(canvas, 16, 22, 222, 142, 12, _wood);
    _box(canvas, 26, 32, 202, 122, 6, const Color(0xFF076B38));
    canvas.drawCircle(const Offset(72, 74), 13, Paint()..color = _wood);
    for (final (x1, y1, x2, y2) in const [
      (72.0, 52.0, 72.0, 45.0),
      (72.0, 103.0, 72.0, 96.0),
      (50.0, 74.0, 43.0, 74.0),
      (101.0, 74.0, 94.0, 74.0),
      (56.0, 58.0, 51.0, 53.0),
      (88.0, 58.0, 93.0, 53.0),
      (56.0, 90.0, 51.0, 95.0),
      (88.0, 90.0, 93.0, 95.0),
    ]) {
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), _pen(_wood, 3));
    }
    canvas.drawPath(
      Path()
        ..moveTo(118, 74)
        ..lineTo(148, 74)
        ..moveTo(140, 66)
        ..lineTo(149, 74)
        ..lineTo(140, 82)
        ..moveTo(48, 124)
        ..lineTo(114, 124)
        ..moveTo(48, 138)
        ..lineTo(90, 138),
      _pen(chalk, 3),
    );
    final leaves = Path()
      ..moveTo(182, 98)
      ..cubicTo(168, 98, 162, 90, 162, 80)
      ..cubicTo(176, 80, 182, 88, 182, 98)
      ..close()
      ..moveTo(182, 92)
      ..cubicTo(182, 78, 190, 72, 202, 72)
      ..cubicTo(202, 86, 194, 92, 182, 92)
      ..close();
    canvas.drawPath(leaves, Paint()..color = const Color(0xFF3DB87E));
    canvas.drawPath(leaves, _pen(leaf, 3));
    canvas.drawLine(const Offset(182, 118), const Offset(182, 86), _pen(leaf, 3));
    _shape(canvas, _darkWood, const [(168, 118), (196, 118), (192, 138), (172, 138)]);
  }

  void _teacher(Canvas canvas) {
    const lapel = Color(0xFF234A73);
    canvas.save();
    canvas.translate(214, 58);
    canvas.scale(2.75);
    canvas.drawCircle(const Offset(24, 6), 6, Paint()..color = const Color(0xFF3A2320));
    paintCartoonFace(canvas, CartoonFace.girl, clothes: _blazer);
    _box(canvas, 7, 49, 34, 17, 0, _blazer);
    _shape(canvas, const Color(0xFFFFF6E2), const [(19, 35.5), (29, 35.5), (24, 57)]);
    canvas.drawPath(
      Path()
        ..moveTo(20, 32.2)
        ..cubicTo(22.5, 33.2, 25.5, 33.2, 28, 32.2)
        ..lineTo(28, 36)
        ..cubicTo(26, 39.5, 22, 39.5, 20, 36)
        ..close(),
      Paint()..color = const Color(0xFFD99B73),
    );
    _shape(canvas, lapel, const [(19, 35), (15, 37), (18, 45), (24, 58), (24, 54)]);
    _shape(canvas, lapel, const [(29, 35), (33, 37), (30, 45), (24, 58), (24, 54)]);
    canvas.drawLine(const Offset(24, 57), const Offset(24, 66), _pen(lapel, 1)..strokeCap = StrokeCap.butt);
    canvas.drawCircle(const Offset(26.5, 61), 1, Paint()..color = _wood);
    canvas.restore();
  }

  static void _box(Canvas canvas, double x, double y, double w, double h, double radius, Color color) =>
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radius)), Paint()..color = color);

  static void _shape(Canvas canvas, Color color, List<(double, double)> points) =>
      canvas.drawPath(Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true), Paint()..color = color);

  static Paint _pen(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
}
