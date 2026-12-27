import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  final List<Map<String, String>> faqs = const [
    {
      'q': 'كيف أستخدم غرفة القياس الافتراضية 3D؟',
      'a': 'يمكنك إدخال قياساتك (الطول والوزن) من شاشة القياس الافتراضية 3D، ثم اختيار قطع القمصان والبناطيل لتجربتها معاً في مجسم ثلاثي الأبعاد 360 درجة.',
    },
    {
      'q': 'كيف يتم توصيل الطلب من أكثر من محل؟',
      'a': 'يقوم نظام خِزانتي بجمع المنتجات من المحلات المختلفة وتنسيق مندوب توصيل موحّد لإيصال جميع القطع بطلب ورسوم توصيل واحدة.',
    },
    {
      'q': 'ما هي سياسة الاستبدال والإرجاع؟',
      'a': 'يمكنك طلب إرجاع أو استبدال أي قطعة خلال 3 أيام من الاستلام بشرط أن تكون بنفس حالتها الأصلية ومرفقة بالبطاقة.',
    },
    {
      'q': 'كيف يمكنني الانضمام كتاجر وعرض محلي؟',
      'a': 'اضغط على خيار "انضم كتاجر" عند تسجيل الدخول، وأدخل بيانات المحل وموقعه، وسيقوم فريقنا بتفعيل الحساب خلال 24 ساعة.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مركز المساعدة والأسئلة الشائعة'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.headset_mic_outlined, size: 48, color: AppColors.gold),
                const SizedBox(height: 12),
                const Text(
                  'هل تحتاج مساعدة إضافية؟',
                  style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text('فريق الدعم الفني متواجد لمساعدتك 24/7', style: TextStyle(color: AppColors.cream)),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.ink),
                  onPressed: () => context.push('/chat/دعم خِزانتي'),
                  icon: const Icon(Icons.chat),
                  label: const Text('التواصل المباشر مع الدعم الفني'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'الأسئلة الشائعة (FAQ)',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final item in faqs)
            ExpansionTile(
              title: Text(item['q']!, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(item['a']!, style: const TextStyle(height: 1.5, color: Colors.black87)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
