import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/garment_painter.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late AnimationController _bikeAnimController;
  late Animation<double> _bikePositionAnim;
  late Animation<double> _titleOpacityAnim;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _bikeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _bikePositionAnim = Tween<double>(begin: -1.2, end: 0.15).animate(
      CurvedAnimation(
        parent: _bikeAnimController,
        curve: Curves.easeOutCubic,
      ),
    );

    _titleOpacityAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _bikeAnimController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
      ),
    );

    _bikeAnimController.forward();
  }

  @override
  void dispose() {
    _bikeAnimController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      context.go('/account-type');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => context.go('/account-type'),
            child: const Text(
              'تخطي',
              style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 🛵 ANIMATED MOTORCYCLE & TRAILING TITLE BANNER
            Container(
              height: 140,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: AnimatedBuilder(
                animation: _bikeAnimController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Road Line Effect
                      Positioned(
                        bottom: 22,
                        left: 20,
                        right: 20,
                        child: Container(
                          height: 2,
                          color: AppColors.gold.withValues(alpha: 0.4),
                        ),
                      ),

                      // Moving Delivery Motorcycle
                      Positioned(
                        bottom: 12,
                        left: size.width * (_bikePositionAnim.value + 0.5),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.two_wheeler,
                                color: AppColors.ink,
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Trailing App Title Logo "خِزانتي"
                      Positioned(
                        left: (size.width * (_bikePositionAnim.value + 0.5)) - 140,
                        bottom: 24,
                        child: Opacity(
                          opacity: _titleOpacityAnim.value,
                          child: const Row(
                            children: [
                              Text(
                                'خِزانتي',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.gold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.flash_on, color: AppColors.gold, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // ONBOARDING SLIDES
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                children: [
                  // SLIDE 1: Delivery & Multi-store
                  _buildSlide(
                    title: 'توصيل موحّد وسريع من كل المحلات',
                    subtitle: 'تصفح محلات ملابسك المفضلة واجمع قطعك المختلفة من أكثر من متجر ليصلك طقمك كاملاً بطلب واحد.',
                    widget: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.stone,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.local_shipping_outlined, size: 70, color: AppColors.ink),
                          SizedBox(height: 12),
                          Text('تجميع تلقائي للطلبيات • رسوم توصيل موحّدة 15 ₪', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink)),
                        ],
                      ),
                    ),
                  ),

                  // SLIDE 2: Clothing Showcase & 3D Fitting
                  _buildSlide(
                    title: 'عرض وتنسيق الملابس في 3D',
                    subtitle: 'جرّب الألوان والقمصان والبناطيل على مجسم بشري ثلاثي الأبعاد يتحرك 360° وتعرف على مقاسك الموصى به.',
                    widget: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.stone,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: CustomPaint(
                            size: const Size.square(110),
                            painter: GarmentPainter(pants: false, color: const Color(0xffb95236)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.stone,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: CustomPaint(
                            size: const Size.square(110),
                            painter: GarmentPainter(pants: true, color: const Color(0xff394f68)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // SLIDE 3: AI Fashion & Instant Search
                  _buildSlide(
                    title: 'تناسق ألوان واقتراحات بالذكاء الاصطناعي',
                    subtitle: 'يقترح عليك التطبيق أطقماً متناسقة الألوان والمقاسات من مختلف المتاجر لتضمن ظهورك بأجمل إطلالة.',
                    widget: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.stone,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_awesome, size: 64, color: AppColors.ink),
                          SizedBox(height: 12),
                          Text(
                            'توصيات ذكية للمقاس والألوان ✨',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PAGE INDICATOR PILLS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? AppColors.ink : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // BOTTOM ACTION BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: AppColors.gold,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: _nextPage,
                child: Text(
                  _currentPage == 2 ? 'ابدأ الآن واستكشف خِزانتي' : 'التالي ➔',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide({
    required String title,
    required String subtitle,
    required Widget widget,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 180, child: widget),
          const SizedBox(height: 28),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
