import 'dart:math' as math;
import 'package:flutter/material.dart';

class Human3dMannequinPainter extends CustomPainter {
  final double rotationDegrees; // 0 to 360 degrees
  final double heightCm;
  final double weightKg;
  final String gender;
  final Color shirtColor;
  final Color pantsColor;
  final bool hasShirt;
  final bool hasPants;
  final String? capturedTextureLabel;

  Human3dMannequinPainter({
    required this.rotationDegrees,
    required this.heightCm,
    required this.weightKg,
    required this.gender,
    required this.shirtColor,
    required this.pantsColor,
    this.hasShirt = true,
    this.hasPants = true,
    this.capturedTextureLabel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Scale factors based on height and weight
    final heightScale = (heightCm / 175.0).clamp(0.8, 1.2);
    final weightWidthScale = (weightKg / 70.0).clamp(0.7, 1.3);

    final isFemale = gender == 'نسائي';
    final rad = rotationDegrees * math.pi / 180;
    final cosR = math.cos(rad);
    final sinR = math.sin(rad);

    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(heightScale, heightScale);

    // Mannequin base shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 150), width: 140 * weightWidthScale, height: 24),
      shadowPaint,
    );

    // Skin & Body paint
    final skinPaint = Paint()
      ..color = isFemale ? const Color(0xffe8c39e) : const Color(0xffdfb892)
      ..style = PaintingStyle.fill;

    final bodyOutlinePaint = Paint()
      ..color = const Color(0xff9a795b)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Head (Sphere effect)
    final headCenter = const Offset(0, -120);
    final headRadius = 22.0;
    canvas.drawCircle(headCenter, headRadius, skinPaint);
    canvas.drawCircle(headCenter, headRadius, bodyOutlinePaint);

    // Neck
    final neckPath = Path()
      ..addRect(Rect.fromCenter(center: const Offset(0, -92), width: 16, height: 18));
    canvas.drawPath(neckPath, skinPaint);

    // Shoulders & Torso 3D coordinates based on rotation
    final shoulderWidth = (isFemale ? 42.0 : 54.0) * weightWidthScale;
    final waistWidth = (isFemale ? 30.0 : 40.0) * weightWidthScale;
    final hipWidth = (isFemale ? 46.0 : 42.0) * weightWidthScale;

    // Torso path (Human silhouette)
    final shoulderL = Offset(-shoulderWidth * cosR, -80);
    final shoulderR = Offset(shoulderWidth * cosR, -80);
    final waistL = Offset(-waistWidth * cosR, -10);
    final waistR = Offset(waistWidth * cosR, -10);
    final hipL = Offset(-hipWidth * cosR, 35);
    final hipR = Offset(hipWidth * cosR, 35);

    final torsoPath = Path()
      ..moveTo(shoulderL.dx, shoulderL.dy)
      ..lineTo(shoulderR.dx, shoulderR.dy)
      ..lineTo(waistR.dx, waistR.dy)
      ..lineTo(hipR.dx, hipR.dy)
      ..lineTo(hipL.dx, hipL.dy)
      ..lineTo(waistL.dx, waistL.dy)
      ..close();

    canvas.drawPath(torsoPath, skinPaint);
    canvas.drawPath(torsoPath, bodyOutlinePaint);

    // Arms
    final armWidth = 14.0 * weightWidthScale;
    final armLeftPath = Path()
      ..moveTo(shoulderL.dx, shoulderL.dy)
      ..lineTo(shoulderL.dx - 18 * cosR, 20)
      ..lineTo(shoulderL.dx - 18 * cosR + armWidth, 20)
      ..lineTo(shoulderL.dx + armWidth, shoulderL.dy)
      ..close();

    final armRightPath = Path()
      ..moveTo(shoulderR.dx, shoulderR.dy)
      ..lineTo(shoulderR.dx + 18 * cosR, 20)
      ..lineTo(shoulderR.dx + 18 * cosR - armWidth, 20)
      ..lineTo(shoulderR.dx - armWidth, shoulderR.dy)
      ..close();

    canvas.drawPath(armLeftPath, skinPaint);
    canvas.drawPath(armLeftPath, bodyOutlinePaint);
    canvas.drawPath(armRightPath, skinPaint);
    canvas.drawPath(armRightPath, bodyOutlinePaint);

    // Legs
    final legLPath = Path()
      ..moveTo(hipL.dx, hipL.dy)
      ..lineTo(-18 * cosR, 140)
      ..lineTo(-4 * cosR, 140)
      ..lineTo(0, hipL.dy)
      ..close();

    final legRPath = Path()
      ..moveTo(hipR.dx, hipR.dy)
      ..lineTo(18 * cosR, 140)
      ..lineTo(4 * cosR, 140)
      ..lineTo(0, hipR.dy)
      ..close();

    canvas.drawPath(legLPath, skinPaint);
    canvas.drawPath(legLPath, bodyOutlinePaint);
    canvas.drawPath(legRPath, skinPaint);
    canvas.drawPath(legRPath, bodyOutlinePaint);

    // 👕 SHIRT CLOTHING OVERLAY (3D Lit Shaded)
    if (hasShirt) {
      final shirtPaint = Paint()
        ..color = shirtColor
        ..style = PaintingStyle.fill;

      final shirtOutline = Paint()
        ..color = Colors.black38
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      final shirtPath = Path()
        ..moveTo(shoulderL.dx - 4, shoulderL.dy - 2)
        ..lineTo(shoulderR.dx + 4, shoulderR.dy - 2)
        ..lineTo(shoulderR.dx + 14 * cosR, 0)
        ..lineTo(waistR.dx + 4, waistR.dy + 15)
        ..lineTo(waistL.dx - 4, waistL.dy + 15)
        ..lineTo(shoulderL.dx - 14 * cosR, 0)
        ..close();

      canvas.drawPath(shirtPath, shirtPaint);
      canvas.drawPath(shirtPath, shirtOutline);

      // Shirt Collar / Neckline V-shape
      final collarPath = Path()
        ..moveTo(-12 * cosR, -80)
        ..lineTo(0, -60)
        ..lineTo(12 * cosR, -80)
        ..close();

      canvas.drawPath(collarPath, Paint()..color = skinPaint.color);
      canvas.drawPath(collarPath, shirtOutline);

      // Camera texture camera indicator on shirt if captured
      if (capturedTextureLabel != null && capturedTextureLabel!.isNotEmpty) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '📸 $capturedTextureLabel',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              backgroundColor: Colors.black54,
            ),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
        textPainter.paint(canvas, Offset(-textPainter.width / 2, -30));
      }
    }

    // 👖 PANTS CLOTHING OVERLAY (3D Lit Shaded)
    if (hasPants) {
      final pantsPaint = Paint()
        ..color = pantsColor
        ..style = PaintingStyle.fill;

      final pantsOutline = Paint()
        ..color = Colors.black38
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      final pantsPath = Path()
        ..moveTo(waistL.dx - 2, waistL.dy + 12)
        ..lineTo(waistR.dx + 2, waistR.dy + 12)
        ..lineTo(hipR.dx + 6 * cosR, hipR.dy + 10)
        ..lineTo(22 * cosR, 138)
        ..lineTo(4 * cosR, 138)
        ..lineTo(0, 50)
        ..lineTo(-4 * cosR, 138)
        ..lineTo(-22 * cosR, 138)
        ..lineTo(hipL.dx - 6 * cosR, hipL.dy + 10)
        ..close();

      canvas.drawPath(pantsPath, pantsPaint);
      canvas.drawPath(pantsPath, pantsOutline);
    }

    // 3D Angle Indicator Line & Lighting effect
    final lightEffectPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12 * (sinR + 1))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(10 * cosR, -40), 60 * weightWidthScale, lightEffectPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(Human3dMannequinPainter oldDelegate) {
    return oldDelegate.rotationDegrees != rotationDegrees ||
        oldDelegate.heightCm != heightCm ||
        oldDelegate.weightKg != weightKg ||
        oldDelegate.gender != gender ||
        oldDelegate.shirtColor != shirtColor ||
        oldDelegate.pantsColor != pantsColor ||
        oldDelegate.capturedTextureLabel != capturedTextureLabel;
  }
}
