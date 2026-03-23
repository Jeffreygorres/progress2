import '../models/chat_model.dart';
import '../models/user_model.dart';
import 'app_state.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  // Store conversations for each user account (userId -> conversations)
  final Map<String, Map<String, ChatConversation>> _userConversations = {};

  // Get the current user's conversations map
  Map<String, ChatConversation> _getCurrentUserConversations() {
    final currentUserId = AppState.currentUser?.uid;
    if (currentUserId == null) return {};

    _userConversations.putIfAbsent(currentUserId, () => {});
    return _userConversations[currentUserId]!;
  }

  // Get or create a conversation with another user for the current user
  ChatConversation getOrCreateConversation(UserModel otherUser) {
    final conversations = _getCurrentUserConversations();
    final currentUser = AppState.currentUser!;

    if (conversations.containsKey(otherUser.uid)) {
      return conversations[otherUser.uid]!;
    }

    final conversation = ChatConversation(
      otherUserId: otherUser.uid,
      otherUserName: otherUser.username,
      otherUserHandle: otherUser.handle,
      messages: [],
    );
    conversations[otherUser.uid] = conversation;
    return conversation;
  }

  // Send a message from current user to another user
  void sendMessage({
    required String receiverId,
    required String receiverName,
    required String receiverHandle,
    required String text,
  }) {
    final currentUser = AppState.currentUser!;
    final message = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: currentUser.uid,
      senderName: currentUser.username,
      text: text,
      timestamp: DateTime.now(),
      isRead: false,
    );

    // Get or create conversation from current user's perspective
    final conversation = getOrCreateConversation(UserModel(
      uid: receiverId,
      username: receiverName,
      handle: receiverHandle,
      email: '',
    ));

    conversation.messages.add(message);
    conversation.lastMessage = message;

    // Also add the message to the receiver's conversation (so they see it when they log in)
    _addMessageToReceiver(receiverId, currentUser, message);
  }

  // Add message to receiver's conversation (so messages persist across accounts)
  void _addMessageToReceiver(String receiverId, UserModel sender, ChatMessage message) {
    // Create a message from the receiver's perspective (they received it)
    final receiverMessage = ChatMessage(
      id: message.id,
      senderId: sender.uid,
      senderName: sender.username,
      text: message.text,
      timestamp: message.timestamp,
      isRead: false,
    );

    // Get or create receiver's conversation map
    _userConversations.putIfAbsent(receiverId, () => {});
    final receiverConversations = _userConversations[receiverId]!;

    // Get or create the conversation for the receiver
    if (!receiverConversations.containsKey(sender.uid)) {
      receiverConversations[sender.uid] = ChatConversation(
        otherUserId: sender.uid,
        otherUserName: sender.username,
        otherUserHandle: sender.handle,
        messages: [],
      );
    }

    final receiverConversation = receiverConversations[sender.uid]!;
    receiverConversation.messages.add(receiverMessage);
    receiverConversation.lastMessage = receiverMessage;
  }

  // Get all conversations for current user
  List<ChatConversation> getConversations() {
    final conversations = _getCurrentUserConversations();
    final list = conversations.values.toList();
    list.sort((a, b) {
      final aTime = a.lastMessage?.timestamp ?? DateTime(2000);
      final bTime = b.lastMessage?.timestamp ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });
    return list;
  }

  // Mark messages as read for the current user
  void markAsRead(String otherUserId) {
    final conversations = _getCurrentUserConversations();
    final conversation = conversations[otherUserId];
    if (conversation != null) {
      for (var message in conversation.messages) {
        if (message.senderId == otherUserId && !message.isRead) {
          message.isRead = true;
        }
      }
    }
  }

  // Get messages between current user and another user
  List<ChatMessage> getMessages(String otherUserId) {
    final conversations = _getCurrentUserConversations();
    final conversation = conversations[otherUserId];
    return conversation?.messages ?? [];
  }

  // Debug method to see all conversations (for testing)
  void printAllConversations() {
    print('=== All Conversations ===');
    for (var userId in _userConversations.keys) {
      print('User: $userId');
      for (var conv in _userConversations[userId]!.values) {
        print('  With: ${conv.otherUserName} (${conv.otherUserId})');
        print('  Messages: ${conv.messages.length}');
        for (var msg in conv.messages) {
          print('    ${msg.senderName}: ${msg.text}');
        }
      }
    }
  }
}