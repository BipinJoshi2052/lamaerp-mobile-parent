import 'package:flutter/material.dart';

/// The app's cartoon people. Used in the pictures, and for a student who has no photo.
enum CartoonFace {
  boy,
  girl,
  curlyBoy,
  mother,

  /// For a student whose gender isn't recorded.
  neutral;

  static CartoonFace forGender(String? gender) => switch (gender?.trim().toLowerCase()) {
        'male' || 'm' || 'boy' => boy,
        'female' || 'f' || 'girl' => girl,
        _ => neutral,
      };
}

/// Draws [face] in a 48 x 48 box, with the head centred on (24, 22). [clothes] adds shoulders in
/// that colour; leave it out when a body is drawn separately.
void paintCartoonFace(Canvas c, CartoonFace face, {Color? clothes}) {
  _hair(c, face, back: true);
  if (clothes != null) _fill(c, Path()..moveTo(7, 50)..cubicTo(7, 39, 14, 35, 24, 35)..cubicTo(34, 35, 41, 39, 41, 50)..close(), clothes);
  _fill(c, Path()..moveTo(20, 28)..lineTo(28, 28)..lineTo(28, 36)..cubicTo(26, 39, 22, 39, 20, 36)..close(), const Color(0xFFD99B73));
  c.drawOval(const Rect.fromLTWH(14, 11, 20, 22), Paint()..color = const Color(0xFFEBB58E));
  _hair(c, face, back: false);
  _stroke(c, Path()..moveTo(20, 23.5)..lineTo(20, 24.5)..moveTo(28, 23.5)..lineTo(28, 24.5), const Color(0xFF2B2230), 2);
  _stroke(c, Path()..moveTo(21, 28)..cubicTo(23, 29.6, 25, 29.6, 27, 28), const Color(0xFF8A4B32), 1.5);
}

void _hair(Canvas c, CartoonFace face, {required bool back}) {
  switch (face) {
    case CartoonFace.boy:
      if (!back) _fill(c, Path()..moveTo(13, 22)..cubicTo(11, 12, 17, 8, 24, 8)..cubicTo(31, 8, 37, 12, 35, 22)..cubicTo(34, 18, 32, 15, 29, 14)..cubicTo(24, 16, 18, 15, 13, 22)..close(), const Color(0xFF2B2230));
    case CartoonFace.girl:
      if (back) _fill(c, Path()..moveTo(11, 21)..cubicTo(11, 11, 16, 7, 24, 7)..cubicTo(32, 7, 37, 11, 37, 21)..lineTo(37, 35)..lineTo(11, 35)..close(), const Color(0xFF3A2320));
      if (!back) _fill(c, Path()..moveTo(13, 23)..cubicTo(13, 15, 17, 11, 24, 11)..cubicTo(31, 11, 35, 15, 35, 23)..cubicTo(31, 22, 27, 20, 25, 16)..cubicTo(23, 20, 18, 22, 13, 23)..close(), const Color(0xFF3A2320));
    case CartoonFace.curlyBoy:
      if (!back) _fill(c, Path()..moveTo(13, 21)..cubicTo(12.53, 20.66, 12.14, 20.22, 11.86, 19.71)..cubicTo(11.58, 19.21, 11.41, 18.64, 11.36, 18.06)..cubicTo(11.32, 17.49, 11.4, 16.9, 11.61, 16.36)..cubicTo(11.81, 15.82, 12.13, 15.32, 12.54, 14.92)..cubicTo(12.96, 14.51, 13.45, 14.2, 14, 14)..cubicTo(13.93, 13.14, 14.08, 12.27, 14.44, 11.48)..cubicTo(14.81, 10.69, 15.37, 10.01, 16.08, 9.51)..cubicTo(16.78, 9, 17.61, 8.69, 18.47, 8.6)..cubicTo(19.33, 8.51, 20.21, 8.65, 21, 9)..cubicTo(21.54, 8.43, 22.21, 7.99, 22.94, 7.73)..cubicTo(23.68, 7.46, 24.47, 7.38, 25.25, 7.47)..cubicTo(26.03, 7.57, 26.78, 7.85, 27.43, 8.29)..cubicTo(28.08, 8.73, 28.62, 9.31, 29, 10)..cubicTo(29.88, 10, 30.74, 10.23, 31.5, 10.67)..cubicTo(32.26, 11.11, 32.89, 11.74, 33.33, 12.5)..cubicTo(33.77, 13.26, 34, 14.12, 34, 15)..cubicTo(34.5, 15.3, 34.92, 15.7, 35.25, 16.18)..cubicTo(35.57, 16.66, 35.79, 17.2, 35.88, 17.77)..cubicTo(35.98, 18.34, 35.95, 18.92, 35.8, 19.48)..cubicTo(35.64, 20.04, 35.37, 20.56, 35, 21)..cubicTo(32, 20, 30, 18, 29, 16)..cubicTo(24, 18, 18, 17, 13, 21)..close(), const Color(0xFF1F1B22));
    case CartoonFace.neutral:
      if (back) _fill(c, Path()..moveTo(12.5, 21)..cubicTo(12, 11, 17, 7, 24, 7)..cubicTo(31, 7, 36, 11, 35.5, 21)..lineTo(35.5, 25)..cubicTo(35, 27, 33.5, 26.5, 33, 25)..lineTo(15, 25)..cubicTo(14.5, 26.5, 13, 27, 12.5, 25)..close(), const Color(0xFF4A2F27));
      if (!back) _fill(c, Path()..moveTo(13.5, 22)..cubicTo(12.5, 13, 17, 9, 24, 9)..cubicTo(31, 9, 35.5, 13, 34.5, 22)..cubicTo(33, 19, 31, 17.5, 29.5, 16.5)..cubicTo(28, 18, 25.5, 18.5, 23, 17.5)..cubicTo(20, 18.7, 16, 18.5, 13.5, 22)..close(), const Color(0xFF4A2F27));
    case CartoonFace.mother:
      if (back) _fill(c, Path()..moveTo(24, 2)..cubicTo(24.94, 2.16, 25.82, 2.54, 26.58, 3.1)..cubicTo(27.34, 3.67, 27.96, 4.41, 28.38, 5.26)..cubicTo(28.8, 6.11, 29.01, 7.05, 29, 8)..cubicTo(34, 10, 37, 14, 37, 21)..lineTo(37, 30)..lineTo(11, 30)..lineTo(11, 21)..cubicTo(11, 14, 14, 10, 19, 8)..cubicTo(18.99, 7.05, 19.2, 6.11, 19.62, 5.26)..cubicTo(20.04, 4.41, 20.66, 3.67, 21.42, 3.1)..cubicTo(22.18, 2.54, 23.06, 2.16, 24, 2)..close(), const Color(0xFF2B2230));
      if (!back) _fill(c, Path()..moveTo(13, 23)..cubicTo(13, 15, 17, 11, 24, 11)..cubicTo(31, 11, 35, 15, 35, 23)..cubicTo(30, 22, 26, 19, 24, 14)..cubicTo(22, 19, 18, 22, 13, 23)..close(), const Color(0xFF2B2230));
  }
}

void _fill(Canvas c, Path p, Color color) => c.drawPath(p, Paint()..color = color);

void _stroke(Canvas c, Path p, Color color, double width) => c.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

/// A face filling a [size] x [size] square. Clip it to a circle for an avatar.
class CartoonFaceView extends StatelessWidget {
  final CartoonFace face;
  final Color clothes;
  final Color background;
  final double size;
  const CartoonFaceView({super.key, required this.face, required this.clothes, required this.background, required this.size});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _FacePainter(face, clothes, background));
}

class _FacePainter extends CustomPainter {
  final CartoonFace face;
  final Color clothes, background;
  _FacePainter(this.face, this.clothes, this.background);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    canvas.scale(size.width / 48, size.height / 48);
    paintCartoonFace(canvas, face, clothes: clothes);
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.face != face || old.clothes != clothes || old.background != background;
}
