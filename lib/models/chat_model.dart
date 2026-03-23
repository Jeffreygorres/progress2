class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'],
      senderId: map['senderId'],
      senderName: map['senderName'],
      text: map['text'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      isRead: map['isRead'] ?? false,
    );
  }
}

class ChatConversation {
  final String otherUserId;
  final String otherUserName;
  final String otherUserHandle;
  final List<ChatMessage> messages;
  ChatMessage? lastMessage;

  ChatConversation({
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserHandle,
    required this.messages,
    this.lastMessage,
  });

  int get unreadCount {
    return messages.where((m) => !m.isRead && m.senderId == otherUserId).length;
  }
}