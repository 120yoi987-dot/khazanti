import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

class AiStylistScreen extends ConsumerStatefulWidget {
  const AiStylistScreen({super.key});

  @override
  ConsumerState<AiStylistScreen> createState() => _AiStylistScreenState();
}

class _AiStylistScreenState extends ConsumerState<AiStylistScreen> {
  final _inputController = TextEditingController();

  final List<Map<String, dynamic>> _chatHistory = [
    {
      'sender': 'ai',
      'text': 'أهلاً بك! أنا "خبير خِزانتي AI للأناقة" 🪄. أخبرني بمناسبتك أو لونك المفضل وأنا سأنسق لك أفضل طقم من المحلات المحلية!',
    },
    {
      'sender': 'user',
      'text': 'عندي مقابلة عمل في رام الله ومحتاج طقم أنيق وغير مبالغ فيه.',
    },
    {
      'sender': 'ai',
      'text': 'اختيار رائع! أنصحك بقميص كتّان باللون الطوبي من متجر (نَسج) مع بنطلون كاجوال كحلي من متجر (مدى). هذا المزيج يعطي انطباعاً مريحاً واحترافياً بنسبة تطابق 98%.',
      'recommendation': {'productId': 0, 'productName': 'قميص كتّان طوبي', 'price': '85 ₪'},
    },
  ];

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _chatHistory.add({'sender': 'user', 'text': text});
        _inputController.clear();
      });

      // Simulate AI response
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            _chatHistory.add({
              'sender': 'ai',
              'text': 'بناءً على اختيارك لكلمة "$text"، أنصحك بطقم القميص القطني الرملي مع البنطلون الكاجوال، مناسب جداً للطقس والراحة أثناء التنقل!',
              'recommendation': {'productId': 2, 'productName': 'قميص قطني رملي', 'price': '95 ₪'},
            });
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.ink),
            SizedBox(width: 8),
            Text('مستشار الأناقة AI Stylist 🪄'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _chatHistory.length,
              itemBuilder: (context, index) {
                final item = _chatHistory[index];
                final isUser = item['sender'] == 'user';

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                    decoration: BoxDecoration(
                      color: isUser ? AppColors.ink : AppColors.stone,
                      borderRadius: BorderRadius.only(
                        topRight: const Radius.circular(20),
                        topLeft: const Radius.circular(20),
                        bottomRight: Radius.circular(isUser ? 4 : 20),
                        bottomLeft: Radius.circular(isUser ? 20 : 4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['text'],
                          style: TextStyle(
                            color: isUser ? AppColors.cream : AppColors.ink,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        if (item.containsKey('recommendation')) ...[
                          const SizedBox(height: 12),
                          Card(
                            color: AppColors.cream,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            child: ListTile(
                              leading: const Icon(Icons.checkroom, color: AppColors.ink),
                              title: Text(item['recommendation']['productName'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              subtitle: Text('السعر: ${item['recommendation']['price']}'),
                              trailing: FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                                onPressed: () => context.push('/product/${item['recommendation']['productId']}'),
                                child: const Text('معاينة القطعة'),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(12),
            color: AppColors.stone,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    decoration: const InputDecoration(
                      hintText: 'اسأل خبير الأناقة AI عن أي طقم أو مناسبة...',
                      fillColor: AppColors.cream,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
