import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/post_model.dart';
import '../services/app_state.dart';
import '../utils/colors.dart';
import '../screens/user_profile_screen.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback onLike, onBookmark, onComment;
  const PostCard({
    required this.post, required this.onLike,
    required this.onBookmark, required this.onComment,
  });

  String _fmt(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';

  void _navigateToProfile(BuildContext context) {
    final user = AppState.getUserById(post.userId);
    if (user != null && AppState.currentUser?.uid != post.userId) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserProfileScreen(user: user),
        ),
      );
    }
  }

  void _toggleFollow(BuildContext context) {
    final isFollowing = AppState.isFollowing(post.userId);
    if (isFollowing) {
      AppState.unfollowUser(post.userId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: BK.card,
          content: Text(
            'Unfollowed ${post.username}',
            style: TextStyle(color: BK.text),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      AppState.followUser(post.userId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: BK.card,
          content: Text(
            'Now following ${post.username}',
            style: TextStyle(color: BK.text),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = post.gameColor;
    final isOwnProfile = AppState.currentUser?.uid == post.userId;
    final isFollowing = !isOwnProfile && AppState.isFollowing(post.userId);

    // Get current user's like/bookmark status
    final currentUserId = AppState.currentUser?.uid;
    final isLiked = currentUserId != null && post.isLikedBy(currentUserId);
    final isBookmarked = currentUserId != null && post.isBookmarkedBy(currentUserId);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: BK.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BK.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _navigateToProfile(context),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color.withOpacity(0.8), color.withOpacity(0.3)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(FontAwesomeIcons.solidUser,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post.username,
                              style: TextStyle(
                                  color: BK.text,
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('${post.handle}  ·  ${post.timeAgo}',
                              style: TextStyle(color: BK.sub, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (!isOwnProfile)
                  GestureDetector(
                    onTap: () => _toggleFollow(context),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: isFollowing
                            ? null
                            : LinearGradient(
                          colors: [BK.accent, BK.pink],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        color: isFollowing ? BK.card : null,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isFollowing ? BK.accent : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isFollowing ? Icons.check : Icons.person_add,
                            color: isFollowing ? BK.accent : Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isFollowing ? 'Following' : 'Follow',
                            style: TextStyle(
                              color: isFollowing ? BK.accent : Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (isOwnProfile)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Text(post.game,
                        style: TextStyle(
                            color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(post.content,
                style: TextStyle(color: BK.text, fontSize: 14, height: 1.5)),
          ),
          const SizedBox(height: 12),
          if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
            ClipRRect(
              child: Image.network(
                post.imageUrl!,
                height: 220, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 80, color: BK.surface,
                  child: Center(
                      child: Icon(Icons.broken_image,
                          color: BK.sub.withOpacity(0.4))),
                ),
              ),
            )
          else
            const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Row(
              children: [
                _ActionBtn(
                  icon: isLiked
                      ? FontAwesomeIcons.solidHeart
                      : FontAwesomeIcons.heart,
                  label: _fmt(post.likes),
                  color: isLiked ? BK.pink : BK.sub,
                  onTap: onLike,
                ),
                const SizedBox(width: 20),
                _ActionBtn(
                  icon: FontAwesomeIcons.comment,
                  label: _fmt(post.comments),
                  color: BK.sub,
                  onTap: onComment,
                ),
                const SizedBox(width: 20),
                _ActionBtn(
                  icon: FontAwesomeIcons.shareNodes,
                  label: _fmt(post.shares),
                  color: BK.sub,
                  onTap: () {},
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onBookmark,
                  child: Icon(
                    isBookmarked
                        ? FontAwesomeIcons.solidBookmark
                        : FontAwesomeIcons.bookmark,
                    color: isBookmarked ? BK.accent : BK.sub, size: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon, required this.label,
    required this.color, required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Row(children: [
      Icon(icon, size: 17, color: color),
      const SizedBox(width: 5),
      Text(label,
          style: TextStyle(
              color: color, fontSize: 13, fontWeight: FontWeight.w600)),
    ]),
  );
}