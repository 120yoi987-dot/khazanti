import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/theme/app_colors.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('مركز الإشعارات والتنبيهات 🔔'),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () {
                ref.read(notificationProvider.notifier).markAllAsRead();
              },
              child: const Text('تحديد الكل كقروء'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 70, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('لا توجد إشعارات جديدة حالياً', style: TextStyle(fontSize: 16)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: notif.isRead ? AppColors.stone : AppColors.gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: notif.isRead ? Colors.transparent : AppColors.gold,
                      width: 1.2,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: notif.isRead ? AppColors.ink : AppColors.gold,
                      child: Icon(
                        Icons.notifications_active,
                        color: notif.isRead ? AppColors.gold : AppColors.ink,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      notif.title,
                      style: TextStyle(
                        fontWeight: notif.isRead ? FontWeight.bold : FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        notif.body,
                        style: const TextStyle(fontSize: 13, color: Colors.black87),
                      ),
                    ),
                    trailing: Text(
                      '${notif.timestamp.hour}:${notif.timestamp.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                    onTap: () {
                      if (notif.actionRoute != null) {
                        context.push(notif.actionRoute!);
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
