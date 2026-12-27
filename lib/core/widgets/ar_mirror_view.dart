import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ArMirrorView extends StatelessWidget {
  final String garmentName;
  final Color garmentColor;

  const ArMirrorView({
    super.key,
    required this.garmentName,
    required this.garmentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('مرآة الواقع المعزز AR • $garmentName'),
      ),
      body: Stack(
        children: [
          // Simulated AR Camera Feed background
          Container(
            color: Colors.black87,
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_outlined, size: 80, color: Colors.white38),
                  SizedBox(height: 12),
                  Text(
                    'تتبع الجسم وموضع الصدر عبر AR Core / AR Kit...',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),

          // AR Overlay Clothing Simulation Bounds
          Center(
            child: Container(
              width: 220,
              height: 280,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gold, width: 2),
                borderRadius: BorderRadius.circular(20),
                color: garmentColor.withValues(alpha: 0.35),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.checkroom, size: 60, color: AppColors.gold),
                  const SizedBox(height: 8),
                  Text(
                    'إسقاط مباشر لـ $garmentName',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.ink),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم التقاط صورة إطلالة الواقع المعزز بنجاح!')),
                );
              },
              icon: const Icon(Icons.camera),
              label: const Text('التقاط صورة الإطلالة AR'),
            ),
          ),
        ],
      ),
    );
  }
}
