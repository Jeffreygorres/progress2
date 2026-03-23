import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/app_state.dart';
import '../services/chat_service.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../utils/colors.dart';
import '../widgets/post_card.dart';
import '../widgets/shared_widgets.dart';
import 'chat/chat_detail_screen.dart';

class UserProfileScreen extends StatefulWidget {
  final UserModel user;
  const UserProfileScreen({super.key, required this.user});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late UserModel _user;
  bool _isFollowing = false;
  final ChatService _chatService = ChatService();

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _isFollowing = AppState.isFollowing(_user.uid);
    AppState.addListener(_onUserChanged);
  }

  @override
  void dispose() {
    AppState.removeListener(_onUserChanged);
    super.dispose();
  }

  void _onUserChanged() {
    setState(() {
      final updatedUser = AppState.getUserById(widget.user.uid);
      if (updatedUser != null) {
        _user = updatedUser;
      }
      _isFollowing = AppState.isFollowing(_user.uid);
    });
  }

  List<PostModel> get _userPosts {
    return AppState.posts.where((p) => p.userId == _user.uid).toList();
  }

  void _toggleFollow() {
    if (_isFollowing) {
      AppState.unfollowUser(_user.uid);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: BK.card,
          content: Text(
            'Unfollowed ${_user.username}',
            style: TextStyle(color: BK.text),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      AppState.followUser(_user.uid);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: BK.card,
          content: Text(
            'Now following ${_user.username}',
            style: TextStyle(color: BK.text),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    setState(() {
      _isFollowing = !_isFollowing;
    });
  }

  void _startChat() {
    _chatService.getOrCreateConversation(_user);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailScreen(otherUser: _user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userPosts = _userPosts;
    final isOwnProfile = AppState.currentUser?.uid == _user.uid;

    return Scaffold(
      backgroundColor: BK.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: BK.bg,
            pinned: true,
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _user.username,
                style: TextStyle(color: BK.text, fontWeight: FontWeight.bold),
              ),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: BK.text),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (!isOwnProfile)
                Row(
                  children: [
                    GestureDetector(
                      onTap: _startChat,
                      child: Container(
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
                          Icons.chat_bubble_outline,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _toggleFollow,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: _isFollowing
                              ? null
                              : LinearGradient(
                            colors: [BK.accent, BK.pink],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          color: _isFollowing ? BK.card : null,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _isFollowing ? BK.accent : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isFollowing ? Icons.check : Icons.person_add,
                              color: _isFollowing ? BK.accent : Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _isFollowing ? 'Following' : 'Follow',
                              style: TextStyle(
                                color: _isFollowing ? BK.accent : Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [BK.accent, BK.pink],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: BK.accent.withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _user.username,
                    style: TextStyle(
                      color: BK.text,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _user.handle,
                    style: TextStyle(color: BK.sub, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _user.bio,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: BK.sub, fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Text(
                            '${_user.posts}',
                            style: TextStyle(
                              color: BK.text,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Posts',
                            style: TextStyle(color: BK.sub, fontSize: 12),
                          ),
                        ],
                      ),
                      Container(width: 1, height: 40, color: BK.border),
                      Column(
                        children: [
                          Text(
                            '${_user.followers}',
                            style: TextStyle(
                              color: BK.text,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Followers',
                            style: TextStyle(color: BK.sub, fontSize: 12),
                          ),
                        ],
                      ),
                      Container(width: 1, height: 40, color: BK.border),
                      Column(
                        children: [
                          Text(
                            '${_user.following}',
                            style: TextStyle(
                              color: BK.text,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Following',
                            style: TextStyle(color: BK.sub, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_user.favoriteGames.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: BK.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: BK.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.games, color: BK.accent, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'Favorite Games',
                                style: TextStyle(
                                  color: BK.text,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: _user.favoriteGames.map((game) {
                              final color = AppState.gameColor(game);
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: color.withOpacity(0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.sports_esports,
                                      color: color,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      game,
                                      style: TextStyle(
                                        color: color,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  Divider(color: BK.border, thickness: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.article, color: BK.accent, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Posts (${userPosts.length})',
                        style: TextStyle(
                          color: BK.text,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          userPosts.isEmpty
              ? SliverFillRemaining(
            child: EmptyState(
              icon: Icons.photo_library,
              message: '${_user.username} hasn\'t posted anything yet.',
            ),
          )
              : SliverList(
            delegate: SliverChildBuilderDelegate(
                  (_, i) => PostCard(
                post: userPosts[i],
                onLike: () {
                  AppState.toggleLike(userPosts[i].id);
                  setState(() {});
                },
                onBookmark: () {
                  AppState.toggleBookmark(userPosts[i].id);
                  setState(() {});
                },
                onComment: () {},
              ),
              childCount: userPosts.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}