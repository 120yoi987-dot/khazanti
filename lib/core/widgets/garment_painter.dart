import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GarmentPainter extends CustomPainter {
  final bool pants;
  final Color color;

  GarmentPainter({required this.pants, required this.color});

  @override
  void paint(Canvas c, Size s) {
    final scale = s.shortestSide / 120;
    c.translate((s.width - 120 * scale) / 2, (s.height - 120 * scale) / 2);
    c.scale(scale);

    final p = Paint()..color = color;

    void shape(List<Offset> points, Color col) {
      c.drawPath(Path()..addPolygon(points, true), p..color = col);
    }

    void seam(double a, double b, double x, double y) {
      c.drawLine(
        Offset(a, b),
        Offset(x, y),
        Paint()
          ..color = Colors.white38
          ..strokeWidth = .8,
      );
    }

    if (pants) {
      shape(const [
        Offset(33, 8),
        Offset(87, 8),
        Offset(97, 110),
        Offset(66, 110),
        Offset(60, 47),
        Offset(54, 110),
        Offset(23, 110),
      ], color);
      seam(33, 16, 87, 16);
      seam(60, 16, 60, 44);
      seam(46, 16, 39, 109);
      seam(74, 16, 81, 109);
      seam(33, 30, 44, 17);
      seam(87, 30, 76, 17);
    } else {
      shape(const [
        Offset(44, 10),
        Offset(76, 10),
        Offset(100, 22),
        Offset(116, 58),
        Offset(96, 67),
        Offset(89, 51),
        Offset(89, 108),
        Offset(31, 108),
        Offset(31, 51),
        Offset(24, 67),
        Offset(4, 58),
        Offset(20, 22),
      ], color);
      shape(const [
        Offset(44, 10),
        Offset(60, 31),
        Offset(76, 10),
      ], Colors.black38);
      shape(const [
        Offset(44, 10),
        Offset(60, 31),
        Offset(42, 24),
      ], Colors.white30);
      shape(const [
        Offset(76, 10),
        Offset(60, 31),
        Offset(78, 24),
      ], Colors.white30);
      seam(60, 31, 60, 108);
      seam(68, 43, 82, 43);
      seam(68, 43, 68, 57);
      seam(82, 43, 82, 57);
      seam(68, 57, 75, 60);
      seam(75, 60, 82, 57);
      for (double y = 34; y < 108; y += 16) {
        c.drawCircle(Offset(60, y), 1.55, p..color = AppColors.cream);
      }
    }
  }

  @override
  bool shouldRepaint(GarmentPainter old) => old.color != color || old.pants != pants;
}
