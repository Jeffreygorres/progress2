import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../services/chat_service.dart';
import '../../services/app_state.dart';
import '../../models/user_model.dart';
import '../../models/chat_model.dart';
import '../../utils/colors.dart';
import '../../widgets/shared_widgets.dart';
import 'chat_detail_screen.dart';

class ChatCenterScreen extends StatefulWidget {
  const ChatCenterScreen({super.key});

  @override
  State<ChatCenterScreen> createState() => _ChatCenterScreenState();
}

class _ChatCenterScreenState extends State<ChatCenterScreen> {
  final ChatService _chatService = ChatService();
  String _searchQuery = '';
  bool _showSearchBar = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Add listener to refresh when user switches account
    AppState.addListener(_onUserChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    AppState.removeListener(_onUserChanged);
    super.dispose();
  }

  void _onUserChanged() {
    setState(() {});
  }

  List<ChatConversation> get _filteredConversations {
    final conversations = _chatService.getConversations();
    if (_searchQuery.isEmpty) return conversations;
    return conversations.where((conv) =>
    conv.otherUserName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        conv.otherUserHandle.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    final conversations = _filteredConversations;
    final otherUsers = AppState.otherUsers;

    return Scaffold(
      backgroundColor: BK.bg,
      appBar: AppBar(
        backgroundColor: BK.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: BK.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: _showSearchBar
            ? TextField(
          controller: _searchController,
          autofocus: true,
          style: TextStyle(color: BK.text, fontSize: 16),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search conversations...',
            hintStyle: TextStyle(color: BK.sub),
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: BK.sub, size: 20),
            suffixIcon: GestureDetector(
              onTap: () {
                setState(() {
                  _showSearchBar = false;
                  _searchQuery = '';
                  _searchController.clear();
                });
              },
              child: Icon(Icons.close, color: BK.sub, size: 20),
            ),
          ),
        )
            : Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [BK.accent, BK.pink],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.chat_bubble, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text(
              'Chat Center',
              style: TextStyle(
                color: BK.text,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: BK.accent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                AppState.currentUser?.username ?? '',
                style: TextStyle(
                  color: BK.accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (!_showSearchBar)
            IconButton(
              icon: Icon(Icons.search, color: BK.accent, size: 22),
              onPressed: () {
                setState(() {
                  _showSearchBar = true;
                });
              },
            ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [BK.accent, BK.pink],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.person_add, color: Colors.white, size: 18),
            ),
            onPressed: () => _showAddUserDialog(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: conversations.isEmpty && otherUsers.isEmpty
            ? Center(
          child: EmptyState(
            icon: Icons.chat_bubble_outline,
            message: 'No conversations yet.\nTap the + button to start chatting!',
          ),
        )
            : conversations.isEmpty && otherUsers.isNotEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: 64,
                color: BK.sub.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No active chats',
                style: TextStyle(
                  color: BK.text,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the + button to start a new conversation',
                style: TextStyle(color: BK.sub, fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _showAddUserDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Start New Chat'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BK.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: conversations.length,
          itemBuilder: (context, index) {
            final conv = conversations[index];
            return _ChatConversationTile(
              conversation: conv,
              onTap: () async {
                _chatService.markAsRead(conv.otherUserId);
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatDetailScreen(
                      otherUser: UserModel(
                        uid: conv.otherUserId,
                        username: conv.otherUserName,
                        handle: conv.otherUserHandle,
                        email: '',
                      ),
                    ),
                  ),
                );
                if (result == true) {
                  setState(() {});
                }
              },
            );
          },
        ),
      ),
    );
  }

  void _showAddUserDialog() {
    final users = AppState.otherUsers;

    showModalBottomSheet(
      context: context,
      backgroundColor: BK.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          String searchQuery = '';
          List<UserModel> filteredUsers = users;

          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            height: MediaQuery.of(ctx).size.height * 0.7,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: BK.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Add New Contact',
                          style: TextStyle(
                            color: BK.text,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [BK.accent, BK.pink],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_add_alt_1,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Search and connect with other gamers',
                    style: TextStyle(color: BK.sub, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    onChanged: (value) {
                      setSheetState(() {
                        searchQuery = value.toLowerCase();
                        if (searchQuery.isEmpty) {
                          filteredUsers = users;
                        } else {
                          filteredUsers = users.where((user) =>
                          user.username.toLowerCase().contains(searchQuery) ||
                              user.handle.toLowerCase().contains(searchQuery)).toList();
                        }
                      });
                    },
                    style: TextStyle(color: BK.text),
                    decoration: InputDecoration(
                      hintText: 'Search players by name or handle...',
                      hintStyle: TextStyle(color: BK.sub),
                      prefixIcon: Icon(Icons.search, color: BK.sub, size: 20),
                      filled: true,
                      fillColor: BK.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: BK.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: BK.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: BK.accent),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: filteredUsers.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_search,
                          size: 48,
                          color: BK.sub.withOpacity(0.3),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          searchQuery.isEmpty
                              ? 'No other players available'
                              : 'No players found for "$searchQuery"',
                          style: TextStyle(color: BK.sub, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        if (searchQuery.isNotEmpty)
                          Text(
                            'Try a different name',
                            style: TextStyle(color: BK.sub, fontSize: 12),
                          ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredUsers.length,
                    itemBuilder: (ctx, index) {
                      final user = filteredUsers[index];
                      final existingConversation = _chatService.getConversations()
                          .any((conv) => conv.otherUserId == user.uid);

                      return GestureDetector(
                        onTap: () {
                          Navigator.pop(ctx);
                          if (existingConversation) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatDetailScreen(
                                  otherUser: user,
                                ),
                              ),
                            ).then((_) => setState(() {}));
                          } else {
                            _chatService.getOrCreateConversation(user);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatDetailScreen(
                                  otherUser: user,
                                ),
                              ),
                            ).then((_) => setState(() {}));
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: BK.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: existingConversation
                                  ? BK.accent.withOpacity(0.3)
                                  : BK.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [BK.accent, BK.pink],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.username,
                                      style: TextStyle(
                                        color: BK.text,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user.handle,
                                      style: TextStyle(
                                        color: BK.sub,
                                        fontSize: 13,
                                      ),
                                    ),
                                    if (user.bio.isNotEmpty && user.bio != 'New to BLYNK! 🎮')
                                      Text(
                                        user.bio,
                                        style: TextStyle(
                                          color: BK.sub,
                                          fontSize: 11,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  gradient: existingConversation
                                      ? LinearGradient(
                                    colors: [BK.accent.withOpacity(0.2), BK.pink.withOpacity(0.2)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                      : null,
                                  color: existingConversation
                                      ? null
                                      : BK.accent.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: existingConversation
                                        ? BK.accent.withOpacity(0.5)
                                        : BK.accent.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      existingConversation
                                          ? Icons.chat_bubble
                                          : Icons.add_circle,
                                      color: BK.accent,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      existingConversation
                                          ? 'Chat'
                                          : 'Add',
                                      style: TextStyle(
                                        color: BK.accent,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ChatConversationTile extends StatelessWidget {
  final ChatConversation conversation;
  final VoidCallback onTap;

  const _ChatConversationTile({
    required this.conversation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = conversation.unreadCount > 0;
    final lastMessage = conversation.lastMessage;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BK.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasUnread ? BK.accent : BK.border,
            width: hasUnread ? 1.5 : 1,
          ),
          boxShadow: hasUnread
              ? [
            BoxShadow(
              color: BK.accent.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [BK.accent, BK.pink],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.otherUserName,
                          style: TextStyle(
                            color: BK.text,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: BK.accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${conversation.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    conversation.otherUserHandle,
                    style: TextStyle(
                      color: BK.sub,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (lastMessage != null)
                    Text(
                      lastMessage.senderId == conversation.otherUserId
                          ? '${lastMessage.senderName}: ${lastMessage.text}'
                          : 'You: ${lastMessage.text}',
                      style: TextStyle(
                        color: hasUnread ? BK.text : BK.sub,
                        fontSize: 13,
                        fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatTime(lastMessage?.timestamp ?? DateTime.now()),
              style: TextStyle(
                color: BK.sub,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${diff.inDays ~/ 7}w';
  }
}