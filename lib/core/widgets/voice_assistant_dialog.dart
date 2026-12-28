import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

void showVoiceAssistantDialog(BuildContext context, Function(String text) onVoiceResult) {
  showDialog(
    context: context,
    builder: (context) {
      return const _VoiceAssistantContent();
    },
  ).then((val) {
    if (val != null && val is String && val.isNotEmpty) {
      onVoiceResult(val);
    }
  });
}

class _VoiceAssistantContent extends StatefulWidget {
  const _VoiceAssistantContent();

  @override
  State<_VoiceAssistantContent> createState() => _VoiceAssistantContentState();
}

class _VoiceAssistantContentState extends State<_VoiceAssistantContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _listeningStateText = 'جاري الاستماع لأمرك الصوتي... 🎙️';
  bool _isRecognized = false;
  String _recognizedQuery = 'قميص كتّان';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Simulate voice recognition
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isRecognized = true;
          _listeningStateText = 'تم التعرف: "ابحث عن قميص كتّان طوبي"';
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mic, color: AppColors.ink),
          SizedBox(width: 8),
          Text('المساعد الصوتي لخِزانتي AI'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withValues(alpha: 0.3 + (_controller.value * 0.4)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.2 * _controller.value),
                      blurRadius: 15 * _controller.value + 5,
                      spreadRadius: 4 * _controller.value,
                    ),
                  ],
                ),
                child: const Icon(Icons.graphic_eq, size: 48, color: AppColors.ink),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            _listeningStateText,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.ink),
          ),
          const SizedBox(height: 8),
          const Text(
            'تحدث بصوتك: "قميص كتان"، "بنطلون كحلي"، "متجر نسج"...',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        if (_isRecognized)
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
            onPressed: () => Navigator.pop(context, _recognizedQuery),
            child: const Text('بحث بالنتيجة'),
          ),
      ],
    );
  }
}
