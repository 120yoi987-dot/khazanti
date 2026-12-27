import '../../../core/network/api_client.dart';
import '../domain/chat_model.dart';

class ChatRepository {
  final ApiClient _apiClient;

  final Map<String, List<ChatMessage>> _mockMessages = {
    'نَسج': [
      ChatMessage(
        id: '1',
        senderName: 'نَسج',
        isMe: false,
        text: 'أهلاً بك في متجر نَسج! كيف يمكننا مساعدتك في اختيار المقاس المناسب؟',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      ChatMessage(
        id: '2',
        senderName: 'أنا',
        isMe: true,
        text: 'مرحباً، قميص الكتّان بالطوبي هل المقاس M مناسب لطول 175؟',
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      ChatMessage(
        id: '3',
        senderName: 'نَسج',
        isMe: false,
        text: 'نعم تماماً! القَصّة مريحة ومناسبة جداً لهذا الطول.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ],
    'مدى': [
      ChatMessage(
        id: '1',
        senderName: 'مدى',
        isMe: false,
        text: 'شكراً لتواصلك معنا! متوفر لدينا خدمة التوصيل الموّحد لجميع المدن.',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ],
  };

  ChatRepository(this._apiClient);

  Future<List<ChatThread>> getChatThreads() async {
    await _apiClient.get('/chat/threads');
    return [
      ChatThread(
        shopName: 'نَسج',
        lastMessage: 'نعم تماماً! القَصّة مريحة ومناسبة جداً لهذا الطول.',
        lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
        unreadCount: 1,
      ),
      ChatThread(
        shopName: 'مدى',
        lastMessage: 'شكراً لتواصلك معنا! متوفر لدينا خدمة التوصيل الموّحد...',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 3)),
        unreadCount: 0,
      ),
    ];
  }

  Future<List<ChatMessage>> getMessages(String shopName) async {
    await _apiClient.get('/chat/$shopName/messages');
    return _mockMessages[shopName] ?? [];
  }

  Future<ChatMessage> sendMessage(String shopName, String text) async {
    await _apiClient.post('/chat/$shopName/messages', {'text': text});
    final newMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderName: 'أنا',
      isMe: true,
      text: text,
      timestamp: DateTime.now(),
    );
    if (!_mockMessages.containsKey(shopName)) {
      _mockMessages[shopName] = [];
    }
    _mockMessages[shopName]!.add(newMsg);
    return newMsg;
  }
}
