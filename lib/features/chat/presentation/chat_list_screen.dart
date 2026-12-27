import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/chat_provider.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threadsAsync = ref.watch(chatThreadsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المحادثات المباشرة مع المحلات'),
      ),
      body: threadsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
        data: (threads) {
          if (threads.isEmpty) {
            return const Center(child: Text('لا توجد محادثات قائمة'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: threads.length,
            separatorBuilder: (_, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final thread = threads[index];
              final hasUnread = thread.unreadCount > 0;

              return Card(
                color: AppColors.stone,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  onTap: () => context.push('/chat/${thread.shopName}'),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.ink,
                    child: Icon(Icons.store, color: AppColors.gold),
                  ),
                  title: Text('متجر ${thread.shopName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(thread.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${thread.lastMessageTime.hour}:${thread.lastMessageTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      if (hasUnread)
                        CircleAvatar(
                          radius: 10,
                          backgroundColor: AppColors.ink,
                          child: Text(
                            '${thread.unreadCount}',
                            style: const TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
