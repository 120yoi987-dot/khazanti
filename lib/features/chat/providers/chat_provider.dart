import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/chat_repository.dart';
import '../domain/chat_model.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ChatRepository(apiClient);
});

final chatThreadsProvider = FutureProvider<List<ChatThread>>((ref) async {
  final repo = ref.watch(chatRepositoryProvider);
  return repo.getChatThreads();
});

class ChatMessagesNotifier extends StateNotifier<AsyncValue<List<ChatMessage>>> {
  final ChatRepository _repository;
  final String shopName;

  ChatMessagesNotifier(this._repository, this.shopName) : super(const AsyncValue.loading()) {
    loadMessages();
  }

  Future<void> loadMessages() async {
    state = const AsyncValue.loading();
    try {
      final messages = await _repository.getMessages(shopName);
      state = AsyncValue.data(messages);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> sendMessage(String text) async {
    if (text.trim().isEmpty) return false;
    try {
      final newMsg = await _repository.sendMessage(shopName, text);
      final current = state.value ?? [];
      state = AsyncValue.data([...current, newMsg]);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final chatMessagesProvider =
    StateNotifierProvider.family<ChatMessagesNotifier, AsyncValue<List<ChatMessage>>, String>(
  (ref, shopName) {
    final repo = ref.watch(chatRepositoryProvider);
    return ChatMessagesNotifier(repo, shopName);
  },
);
