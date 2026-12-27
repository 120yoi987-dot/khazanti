import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class WalkthroughStep {
  final String title;
  final String description;
  final IconData icon;

  const WalkthroughStep({
    required this.title,
    required this.description,
    required this.icon,
  });
}

class AppWalkthroughOverlay extends StatefulWidget {
  final VoidCallback onCompleted;

  const AppWalkthroughOverlay({
    super.key,
    required this.onCompleted,
  });

  @override
  State<AppWalkthroughOverlay> createState() => _AppWalkthroughOverlayState();
}

class _AppWalkthroughOverlayState extends State<AppWalkthroughOverlay> {
  int _currentStep = 0;

  final List<WalkthroughStep> _steps = const [
    WalkthroughStep(
      title: 'مرحباً بك في خِزانتي! 🛍️',
      description: 'جولة سريعة لمعرفة كيف تختار وتجرب وتشتري ملابسك بسهولة.',
      icon: Icons.waving_hand,
    ),
    WalkthroughStep(
      title: 'غرفة القياس 3D المجسم البشري 👕',
      description: 'جرّب تنسيق القمصان والبناطيل على مجسم بشري 3D يتحرك 360 درجة بنفس قياسات طولك ووزنك.',
      icon: Icons.accessibility_new,
    ),
    WalkthroughStep(
      title: 'السلة الموحدة لجميع المحلات 🚚',
      description: 'اجمع قطع ملابسك من محلات مختلفة بطلب وتوصيل موحّد بـ 15 ₪ فقط.',
      icon: Icons.shopping_bag_outlined,
    ),
    WalkthroughStep(
      title: 'توصيات التناسق بالذكاء الاصطناعي 🪄',
      description: 'يقترح عليك النظام أطقماً متناسقة الألوان والمقاسات بنسبة تطابق عالية.',
      icon: Icons.auto_awesome,
    ),
  ];

  void _next() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
    } else {
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];

    return Material(
      color: Colors.black.withValues(alpha: 0.75),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Spotlight Card
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.ink,
                      child: Icon(step.icon, size: 40, color: AppColors.gold),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      step.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      step.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Progress Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _steps.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentStep == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentStep == index ? AppColors.ink : Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        TextButton(
                          onPressed: widget.onCompleted,
                          child: const Text('إغلاق الجولة', style: TextStyle(color: Colors.grey)),
                        ),
                        const Spacer(),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.ink,
                            foregroundColor: AppColors.gold,
                            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                          ),
                          onPressed: _next,
                          child: Text(
                            _currentStep == _steps.length - 1 ? 'إنهاء ابدأ الآن' : 'التالي ➔',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
