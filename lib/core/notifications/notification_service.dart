import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;
  final String? actionRoute;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
    this.actionRoute,
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? timestamp,
    bool? isRead,
    String? actionRoute,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      actionRoute: actionRoute ?? this.actionRoute,
    );
  }
}

class NotificationNotifier extends StateNotifier<List<NotificationItem>> {
  NotificationNotifier()
      : super([
          NotificationItem(
            id: 'notif_1',
            title: '🚚 تحديث حالة الطلب #ORD-1042',
            body: 'طلبك خرج الآن مع المندوب وفي طريقه لعنوانك في رام الله.',
            timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
            actionRoute: '/orders-history',
          ),
          NotificationItem(
            id: 'notif_2',
            title: '💬 رسالة جديدة من متجر نَسج',
            body: 'أهلاً بك! مقاس L متوفر بلون طوبي وأسود.',
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
            actionRoute: '/chat/نَسج',
          ),
          NotificationItem(
            id: 'notif_3',
            title: '🎉 خصم خاص 20% على القمصان',
            body: 'احصل على خصم حصري عند طلب قميصين معاً من متجر خيط.',
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
            actionRoute: '/shop-details/خيط',
          ),
        ]);

  void addNotification({
    required String title,
    required String body,
    String? actionRoute,
  }) {
    final newNotif = NotificationItem(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      timestamp: DateTime.now(),
      actionRoute: actionRoute,
    );
    state = [newNotif, ...state];
  }

  void markAllAsRead() {
    state = state.map((n) => n.copyWith(isRead: true)).toList();
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, List<NotificationItem>>((ref) {
  return NotificationNotifier();
});
