// The drawing itself comes from the approved design (first screen, option 2: Morning at school).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/brand.dart';
import '../theme/app_colors.dart';
import 'cartoon_face.dart';

/// Children walking to school in the morning. Stands still when the phone asks for less motion.
class SchoolScene extends StatefulWidget {
  final String semanticLabel;
  const SchoolScene({super.key, required this.semanticLabel});

  @override
  State<SchoolScene> createState() => _SchoolSceneState();
}

class _SchoolSceneState extends State<SchoolScene> with SingleTickerProviderStateMixin {
  // Every movement repeats a whole number of times in this period, so the loop has no jump.
  static const _seconds = 120;
  late final _clock = AnimationController(vsync: this, duration: const Duration(seconds: _seconds));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: widget.semanticLabel,
        child: RepaintBoundary(
          child: AspectRatio(aspectRatio: 320 / 270, child: CustomPaint(painter: _ScenePainter(_clock))),
        ),
      );
}

class _ScenePainter extends CustomPainter {
  final Animation<double> clock;
  _ScenePainter(this.clock) : super(repaint: clock);

  /// Swings smoothly from [a] to [b] and back once every [period] seconds.
  double _swing(double t, double period, double a, double b, [double shift = 0]) =>
      a + (b - a) * (1 - math.cos((t / period + shift) * 2 * math.pi)) / 2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320, size.height / 270);
    _draw(canvas, clock.value * _SchoolSceneState._seconds);
  }

  void _draw(Canvas c, double t) {
    // Sun
    c.save();
    c.translate(0, _swing(t, 12, 6, -4));
    c.save();
    c.translate(252, 62);
    c.rotate(t / 40 * 2 * math.pi);
    c.translate(-252, -62);
    _stroke(c, Path()..moveTo(252, 22)..lineTo(252, 13)..moveTo(252, 111)..lineTo(252, 102)..moveTo(212, 62)..lineTo(203, 62)..moveTo(301, 62)..lineTo(292, 62)..moveTo(224, 34)..lineTo(218, 28)..moveTo(286, 96)..lineTo(280, 90)..moveTo(224, 90)..lineTo(218, 96)..moveTo(286, 28)..lineTo(280, 34), Brand.accent, 5);
    c.restore();
    _circle(c, 252, 62, 27, Brand.accent);
    c.restore();

    // Mountain, hills and cloud
    _fill(c, Path()..moveTo(0, 226)..lineTo(0, 182)..lineTo(48, 104)..lineTo(74, 140)..lineTo(100, 110)..lineTo(180, 226)..close(), const Color(0xFF8FB6CF));
    _fill(c, Path()..moveTo(48, 104)..lineTo(35, 126)..lineTo(45, 122)..lineTo(51, 129)..lineTo(59, 123)..lineTo(65, 126)..close(), const Color(0xFFFFFFFF));
    _fill(c, Path()..moveTo(190, 226)..cubicTo(210, 152, 266, 138, 320, 166)..lineTo(320, 226)..close(), const Color(0xFF8BD0A4));
    c.save();
    c.translate(_swing(t, 20, -8, 18), 0);
    _fill(c, Path()..moveTo(30, 52)..cubicTo(29.93, 50.31, 30.26, 48.63, 30.94, 47.09)..cubicTo(31.63, 45.54, 32.67, 44.18, 33.97, 43.1)..cubicTo(35.27, 42.02, 36.8, 41.25, 38.44, 40.86)..cubicTo(40.09, 40.47, 41.8, 40.46, 43.45, 40.84)..cubicTo(45.09, 41.22, 46.63, 41.97, 47.94, 43.04)..cubicTo(49.25, 44.11, 50.3, 45.46, 51, 47)..cubicTo(52.17, 46.19, 53.51, 45.66, 54.92, 45.47)..cubicTo(56.33, 45.27, 57.76, 45.42, 59.11, 45.88)..cubicTo(60.45, 46.35, 61.66, 47.13, 62.65, 48.16)..cubicTo(63.63, 49.19, 64.36, 50.43, 64.77, 51.8)..cubicTo(65.18, 53.16, 65.26, 54.6, 65, 56)..cubicTo(66.2, 56.65, 67.22, 57.59, 67.95, 58.75)..cubicTo(68.68, 59.9, 69.11, 61.22, 69.19, 62.58)..cubicTo(69.27, 63.95, 68.99, 65.31, 68.4, 66.53)..cubicTo(67.8, 67.76, 66.9, 68.82, 65.78, 69.6)..cubicTo(64.66, 70.38, 63.36, 70.86, 62, 71)..lineTo(32, 71)..cubicTo(30.33, 70.67, 28.77, 69.92, 27.47, 68.82)..cubicTo(26.17, 67.71, 25.18, 66.3, 24.58, 64.7)..cubicTo(23.98, 63.11, 23.8, 61.39, 24.05, 59.7)..cubicTo(24.31, 58.02, 24.99, 56.43, 26.03, 55.08)..cubicTo(27.07, 53.73, 28.43, 52.67, 30, 52)..close(), const Color(0xFFFFFFFF));
    c.restore();
    _fill(c, Path()..moveTo(0, 262)..lineTo(0, 206)..cubicTo(50, 194, 110, 192, 160, 194)..cubicTo(210, 196, 270, 196, 320, 204)..lineTo(320, 262)..cubicTo(320, 267, 316, 270, 312, 270)..lineTo(8, 270)..cubicTo(4, 270, 0, 267, 0, 262)..close(), const Color(0xFF4FB077));
    _fill(c, Path()..moveTo(136, 206)..lineTo(184, 206)..lineTo(218, 270)..lineTo(102, 270)..close(), const Color(0xFFF6E3BC));

    // Flag
    _stroke(c, Path()..moveTo(160, 64)..lineTo(160, 22), const Color(0xFF34463C), 3);
    c.save();
    c.translate(161, 32);
    c.skew(0, _swing(t, 4, -0.09, 0.1));
    c.translate(-161, -32);
    _fill(c, Path()..moveTo(161, 22)..cubicTo(171, 17, 179, 27, 193, 22)..lineTo(193, 42)..cubicTo(179, 47, 171, 37, 161, 42)..close(), Brand.primary);
    _fill(c, Path()..moveTo(161, 29)..cubicTo(171, 24, 179, 34, 193, 29)..lineTo(193, 34)..cubicTo(179, 39, 171, 29, 161, 34)..close(), Brand.accent);
    c.restore();

    // School
    _rect(c, 56, 126, 208, 82, 6, const Color(0xFFFFFFFF));
    _fill(c, Path()..moveTo(50, 128)..lineTo(66, 108)..lineTo(254, 108)..lineTo(270, 128)..close(), AppColors.primaryLight);
    _fill(c, Path()..moveTo(126, 208)..lineTo(126, 104)..lineTo(194, 104)..lineTo(194, 208)..close(), const Color(0xFFFFF6E3));
    _fill(c, Path()..moveTo(118, 106)..lineTo(160, 66)..lineTo(202, 106)..close(), Brand.primary);
    _circle(c, 160, 124, 15.5, Brand.primary);
    _circle(c, 160, 124, 12.5, const Color(0xFFFFFFFF));
    c.save();
    c.translate(160, 124);
    c.rotate(t / 12 * 2 * math.pi);
    _stroke(c, Path()..moveTo(0, 0)..lineTo(0, -9), const Color(0xFF13211A), 2.2);
    c.restore();
    _stroke(c, Path()..moveTo(160, 124)..lineTo(155, 128), const Color(0xFFD61F26), 2.2);
    _fill(c, Path()..moveTo(144, 208)..lineTo(144, 170)..cubicTo(144, 160, 151, 154, 160, 154)..cubicTo(169, 154, 176, 160, 176, 170)..lineTo(176, 208)..close(), const Color(0xFF8A4704));
    _stroke(c, Path()..moveTo(160, 157)..lineTo(160, 207), Brand.accent, 2);
    _rect(c, 68, 142, 20, 22, 4, const Color(0xFFDCEBFB));
    _stroke(c, Path()..moveTo(78, 143)..lineTo(78, 163)..moveTo(69, 153)..lineTo(87, 153), const Color(0xFFFFFFFF), 2);
    _rect(c, 97, 142, 20, 22, 4, const Color(0xFFDCEBFB));
    _stroke(c, Path()..moveTo(107, 143)..lineTo(107, 163)..moveTo(98, 153)..lineTo(116, 153), const Color(0xFFFFFFFF), 2);
    _rect(c, 203, 142, 20, 22, 4, const Color(0xFFDCEBFB));
    _stroke(c, Path()..moveTo(213, 143)..lineTo(213, 163)..moveTo(204, 153)..lineTo(222, 153), const Color(0xFFFFFFFF), 2);
    _rect(c, 232, 142, 20, 22, 4, const Color(0xFFDCEBFB));
    _stroke(c, Path()..moveTo(242, 143)..lineTo(242, 163)..moveTo(233, 153)..lineTo(251, 153), const Color(0xFFFFFFFF), 2);
    _rect(c, 68, 176, 49, 8, 4, const Color(0xFFC5E7D2));
    _rect(c, 203, 176, 49, 8, 4, const Color(0xFFC5E7D2));

    // Children
    _child(c, t, 88, 262, CartoonFace.boy, const Color(0xFF2374CE), 0);
    _child(c, t, 160, 266, CartoonFace.girl, const Color(0xFFE0588A), 0.25);
    _child(c, t, 232, 262, CartoonFace.curlyBoy, const Color(0xFF8A55D0), 0.5);
  }

  /// One child walking, standing on ([x], [y]). [shift] keeps the three out of step.
  void _child(Canvas c, double t, double x, double y, CartoonFace face, Color clothes, double shift) {
    final girl = face == CartoonFace.girl;
    final legs = girl ? const Color(0xFFEBB58E) : const Color(0xFF2B3A55);
    c.save();
    c.translate(x, y);
    c.scale(0.92, 0.92);
    c.translate(0, _swing(t, 0.5, 0, -2.5, shift));
    _stroke(c, Path()..moveTo(-6, -20)..lineTo(-6, -20 + 17 * _swing(t, 1, 1, 0.72, shift)), legs, 7);
    _stroke(c, Path()..moveTo(6, -20)..lineTo(6, -20 + 17 * _swing(t, 1, 0.72, 1, shift)), legs, 7);
    _rect(c, -17, -44, 34, 26, 8, Brand.accent);
    _stroke(c, Path()..moveTo(-12, -40)..lineTo(-17, -24)..moveTo(12, -40)..lineTo(17, -24), clothes, 6.5);
    if (girl) {
      _fill(c, Path()..moveTo(-17, -13)..lineTo(-12, -37)..cubicTo(-11, -45, -6, -48, 0, -48)..cubicTo(6, -48, 11, -45, 12, -37)..lineTo(17, -13)..close(), clothes);
    } else {
      _fill(c, Path()..moveTo(-13, -17)..lineTo(-13, -35)..cubicTo(-13, -44, -7, -48, 0, -48)..cubicTo(7, -48, 13, -44, 13, -35)..lineTo(13, -17)..close(), clothes);
    }
    _stroke(c, Path()..moveTo(-7, -47)..lineTo(-7, -33)..moveTo(7, -47)..lineTo(7, -33), Brand.accent, 3);
    c.translate(-30, -90);
    c.scale(1.25, 1.25);
    paintCartoonFace(c, face);
    c.restore();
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

  void _circle(Canvas c, double x, double y, double r, Color color) => c.drawCircle(Offset(x, y), r, Paint()..color = color);

  void _rect(Canvas c, double x, double y, double w, double h, double r, Color color) =>
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)), Paint()..color = color);

  @override
  bool shouldRepaint(_ScenePainter old) => false;
}
