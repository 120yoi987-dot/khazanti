import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/human_mannequin_painter.dart';
import '../../market/domain/product.dart';
import '../../market/providers/market_providers.dart';
import '../providers/fitting_provider.dart';
import 'outfit_voting_dialog.dart';

class VirtualFittingScreen extends ConsumerStatefulWidget {
  final int? initialProductId;
  const VirtualFittingScreen({super.key, this.initialProductId});

  @override
  ConsumerState<VirtualFittingScreen> createState() => _VirtualFittingScreenState();
}

class _VirtualFittingScreenState extends ConsumerState<VirtualFittingScreen> {
  int topIndex = 0;
  int pantsIndex = 1;
  double _rotationAngle = 0.0; // 0 to 360 degrees
  String? _capturedPhotoLabel;

  @override
  Widget build(BuildContext context) {
    final avatar = ref.watch(fittingAvatarProvider);
    final fitRec = ref.watch(fitRecommendationProvider);
    final productsState = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('غرفة القياس 3D المجسم البشري'),
        actions: [
          IconButton(
            tooltip: 'تصويت الأصدقاء للإطلالة 🗳️',
            icon: const Icon(Icons.how_to_vote_outlined),
            onPressed: () {
              showOutfitVotingDialog(context, 'طقم كاجوال 3D');
            },
          ),
          IconButton(
            tooltip: 'مسح كاميرا النقشة 📷',
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: _openCameraTextureScanner,
          ),
          IconButton(
            tooltip: 'تغيير إعدادات المجسم',
            icon: const Icon(Icons.accessibility_new),
            onPressed: _showAvatarSettings,
          ),
        ],
      ),
      body: productsState.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('لا توجد قطع معروضة للقياس حالياً'));
          }

          final tops = products.where((p) => !p.pants).toList();
          final pants = products.where((p) => p.pants).toList();

          final topProduct = tops.isNotEmpty ? tops[topIndex % tops.length] : products.first;
          final pantsProduct = pants.isNotEmpty ? pants[pantsIndex % pants.length] : products.last;
          final totalPrice = topProduct.price + pantsProduct.price;

          return Column(
            children: [
              // AI Fit Recommendation Banner
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: AppColors.ink),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'توصية خِزانتي AI: المقاس الموصى به (${fitRec.recommendedSize}) بنسبة ${fitRec.matchPercentage}%',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.ink),
                          ),
                          Text(
                            fitRec.adviceNote,
                            style: const TextStyle(fontSize: 11, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Interactive 360° Human 3D Mannequin View
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Stack(
                    children: [
                      // Gesture Detector for 360-degree rotation
                      GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            _rotationAngle = (_rotationAngle + details.delta.dx * 0.8) % 360;
                            if (_rotationAngle < 0) _rotationAngle += 360;
                          });
                        },
                        child: Center(
                          child: SizedBox(
                            width: 280,
                            height: 380,
                            child: CustomPaint(
                              painter: Human3dMannequinPainter(
                                rotationDegrees: _rotationAngle,
                                heightCm: avatar.heightCm,
                                weightKg: avatar.weightKg,
                                gender: avatar.gender,
                                shirtColor: AppColors.shades[topProduct.color] ?? AppColors.accentRed,
                                pantsColor: AppColors.shades[pantsProduct.color] ?? AppColors.accentBlue,
                                capturedTextureLabel: _capturedPhotoLabel,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Top Badges (Angle & Avatar Info)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Chip(
                          avatar: const Icon(Icons.threed_rotation, size: 18),
                          label: Text('${avatar.gender} • ${_rotationAngle.toInt()}° • ${fitRec.recommendedSize}'),
                          backgroundColor: AppColors.cream,
                        ),
                      ),

                      Positioned(
                        top: 12,
                        left: 12,
                        child: IconButton.filledTonal(
                          tooltip: 'التقاط صوره وإسقاطها 📷',
                          icon: const Icon(Icons.camera_alt),
                          onPressed: _openCameraTextureScanner,
                        ),
                      ),

                      // Bottom Drag Instructions Hint
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.ink.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.touch_app, size: 16, color: AppColors.gold),
                                  SizedBox(width: 6),
                                  Text(
                                    'اسحب أفقياً لدوران المجسم البشري 360°',
                                    style: TextStyle(color: AppColors.cream, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Outfit Selection & Purchase Controls
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'تنسيق الطقم الكامل',
                          style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'الإجمالي: ${totalPrice.toInt()} ₪',
                          style: const TextStyle(color: AppColors.cream, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Tops selection
                    if (tops.isNotEmpty)
                      Row(
                        children: [
                          const SizedBox(width: 70, child: Text('القميص:', style: TextStyle(color: AppColors.cream))),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (int i = 0; i < tops.length; i++)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: ChoiceChip(
                                        selected: i == (topIndex % tops.length),
                                        label: Text('${tops[i].name} (${tops[i].shop})'),
                                        onSelected: (_) => setState(() => topIndex = i),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    // Pants selection
                    if (pants.isNotEmpty)
                      Row(
                        children: [
                          const SizedBox(width: 70, child: Text('البنطلون:', style: TextStyle(color: AppColors.cream))),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (int i = 0; i < pants.length; i++)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: ChoiceChip(
                                        selected: i == (pantsIndex % pants.length),
                                        label: Text('${pants[i].name} (${pants[i].shop})'),
                                        onSelected: (_) => setState(() => pantsIndex = i),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.ink,
                      ),
                      onPressed: () {
                        adjustBag(
                          ref,
                          ProductVariant(
                            id: topProduct.id,
                            color: topProduct.color,
                            size: fitRec.recommendedSize,
                          ),
                          1,
                        );
                        adjustBag(
                          ref,
                          ProductVariant(
                            id: pantsProduct.id,
                            color: pantsProduct.color,
                            size: fitRec.recommendedSize,
                          ),
                          1,
                        );
                        context.push('/bag');
                      },
                      child: Text(
                        'أضف الطقم كاملاً بمقاس (${fitRec.recommendedSize}) للسلة',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openCameraTextureScanner() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.camera_alt, color: AppColors.ink),
                  SizedBox(width: 10),
                  Text('التقاط/رفع صورة لإسقاط النقشة 3D', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'التقط صورة لقطعة ملابسك أو اختر صورة من المعرض وسيتم تحليل النقشة وإسقاطها فوراً على المجسم البشري.',
                style: TextStyle(color: Colors.black87, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.ink,
                  child: Icon(Icons.photo_camera, color: AppColors.gold),
                ),
                title: const Text('التقاط صورة عبر كاميرا الجهاز'),
                subtitle: const Text('تفريغ وتقطيع آلي لنقشة القميص'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _capturedPhotoLabel = 'تم تطبيق نقشة الكاميرا 📷');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم التقاط الصورة وإسقاط القماش على المجسم بنجاح!')),
                  );
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.stone,
                  child: Icon(Icons.photo_library, color: AppColors.ink),
                ),
                title: const Text('اختيار من معرض الصور'),
                subtitle: const Text('JPG / PNG / WEBP'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _capturedPhotoLabel = 'تم استيراد القماش من المعرض 🖼️');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم استيراد الصورة وإسقاطها على المجسم!')),
                  );
                },
              ),
              if (_capturedPhotoLabel != null) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _capturedPhotoLabel = null);
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text('إزالة النقشة المستوردة', style: TextStyle(color: Colors.red)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showAvatarSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final avatar = ref.watch(fittingAvatarProvider);

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('إعدادات القياسات والمجسم 3D', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('النوع: '),
                      ChoiceChip(
                        label: const Text('رجالي'),
                        selected: avatar.gender == 'رجالي',
                        onSelected: (_) {
                          ref.read(fittingAvatarProvider.notifier).updateAvatar(gender: 'رجالي');
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('نسائي'),
                        selected: avatar.gender == 'نسائي',
                        onSelected: (_) {
                          ref.read(fittingAvatarProvider.notifier).updateAvatar(gender: 'نسائي');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('الطول: ${avatar.heightCm.toInt()} سم'),
                  Slider(
                    value: avatar.heightCm,
                    min: 140,
                    max: 200,
                    activeColor: AppColors.ink,
                    onChanged: (v) {
                      ref.read(fittingAvatarProvider.notifier).updateAvatar(heightCm: v);
                    },
                  ),
                  Text('الوزن: ${avatar.weightKg.toInt()} كغم'),
                  Slider(
                    value: avatar.weightKg,
                    min: 40,
                    max: 120,
                    activeColor: AppColors.ink,
                    onChanged: (v) {
                      ref.read(fittingAvatarProvider.notifier).updateAvatar(weightKg: v);
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('حفظ القياسات'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
