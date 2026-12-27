class ChatMessage {
  final String id;
  final String senderName;
  final bool isMe;
  final String text;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.isMe,
    required this.text,
    required this.timestamp,
  });
}

class ChatThread {
  final String shopName;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  const ChatThread({
    required this.shopName,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
  });
}
