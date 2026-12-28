import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

void showOutfitVotingDialog(BuildContext context, String outfitTitle) {
  int upvotes = 12;
  int downvotes = 1;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            backgroundColor: AppColors.cream,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Row(
              children: [
                Icon(Icons.how_to_vote, color: AppColors.ink),
                SizedBox(width: 8),
                Text('تصويت الأصدقاء للإطلالة 🗳️'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إطلالة 3D: $outfitTitle',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text('شارك رابط هذه الإطلالة 3D مع أصدقائك للحصول على آرائهم وتصويتهم قبل الشراء!'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.thumb_up, color: Colors.green, size: 30),
                            onPressed: () {
                              setModalState(() => upvotes++);
                            },
                          ),
                          Text('$upvotes إعجاب 👍', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 30, child: VerticalDivider()),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.thumb_down, color: Colors.red, size: 30),
                            onPressed: () {
                              setModalState(() => downvotes++);
                            },
                          ),
                          Text('$downvotes لم يعجبهم 👎', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إغلاق'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ رابط تصويت الإطلالة لمشاركتها مع أصدقائك!')),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('مشاركة رابط التصويت'),
              ),
            ],
          );
        },
      );
    },
  );
}
