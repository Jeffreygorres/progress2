import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../../models/post_model.dart';
import '../../utils/colors.dart';
import '../../widgets/shared_widgets.dart';
import 'user_profile_screen.dart';

class CommentsSheet extends StatefulWidget {
  final PostModel post;
  final VoidCallback onChanged;
  const CommentsSheet({super.key, required this.post, required this.onChanged});
  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _ctrl = TextEditingController();

  void _send() {
    if (_ctrl.text.trim().isEmpty) return;
    final user = AppState.currentUser!;
    setState(() {
      widget.post.commentList.add(CommentModel(
        userId: user.uid,
        username: user.username,
        text: _ctrl.text.trim(),
        createdAt: DateTime.now(),
      ));
      widget.post.comments++;
      _ctrl.clear();
    });
    widget.onChanged();
  }

  void _toggleCommentLike(int index) {
    final comment = widget.post.commentList[index];
    final currentUserId = AppState.currentUser?.uid;
    if (currentUserId != null) {
      setState(() {
        comment.toggleLike(currentUserId);
      });
      widget.onChanged();
    }
  }

  void _deleteComment(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BK.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Delete Comment',
          style: TextStyle(color: BK.text, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete this comment?',
          style: TextStyle(color: BK.sub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: BK.sub),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                widget.post.commentList.removeAt(index);
                widget.post.comments--;
              });
              widget.onChanged();
              Navigator.pop(ctx);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: BK.card,
                  content: Text(
                    'Comment deleted',
                    style: TextStyle(color: BK.text),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Delete',
              style: TextStyle(color: BK.error, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _reportComment(int index) {
    final comment = widget.post.commentList[index];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BK.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Report Comment',
          style: TextStyle(color: BK.text, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report comment from ${comment.username}?',
              style: TextStyle(color: BK.text),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BK.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BK.border),
              ),
              child: Text(
                comment.text,
                style: TextStyle(color: BK.sub, fontSize: 13),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This comment will be reported to moderators.',
              style: TextStyle(color: BK.sub, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: BK.sub),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: BK.card,
                  content: Text(
                    'Comment reported. Thank you for your feedback.',
                    style: TextStyle(color: BK.text),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Report',
              style: TextStyle(color: BK.error),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${diff.inDays ~/ 7}w ago';
  }

  String _formatLikes(int likes) {
    if (likes == 0) return '';
    if (likes >= 1000) return '${(likes / 1000).toStringAsFixed(1)}k';
    return '$likes';
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = AppState.currentUser?.uid;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (_, ctrl) => Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: BK.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Comments (${widget.post.commentList.length})',
            style: TextStyle(
              color: BK.text,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Divider(color: BK.border, height: 20),
          Expanded(
            child: widget.post.commentList.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.comment, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No comments yet.\nBe the first!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              controller: ctrl,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.post.commentList.length,
              itemBuilder: (_, i) {
                final c = widget.post.commentList[i];
                final isOwner = c.userId == currentUserId;
                final isPostOwner = widget.post.userId == currentUserId;
                final isLiked = currentUserId != null && c.isLikedBy(currentUserId);
                final likeCount = _formatLikes(c.likes);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          final user = AppState.getUserById(c.userId);
                          if (user != null && user.uid != currentUserId) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => UserProfileScreen(user: user),
                              ),
                            );
                          }
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [BK.accent, BK.pink],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: BK.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: BK.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    c.username,
                                    style: TextStyle(
                                      color: BK.accent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatTime(c.createdAt),
                                    style: TextStyle(
                                      color: BK.sub,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                c.text,
                                style: TextStyle(
                                  color: BK.text,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => _toggleCommentLike(i),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isLiked
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isLiked ? BK.pink : BK.sub,
                                          size: 16,
                                        ),
                                        if (likeCount.isNotEmpty) ...[
                                          const SizedBox(width: 4),
                                          Text(
                                            likeCount,
                                            style: TextStyle(
                                              color: isLiked ? BK.pink : BK.sub,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  if (isOwner || isPostOwner)
                                    PopupMenuButton<String>(
                                      icon: Icon(Icons.more_vert, color: BK.sub, size: 18),
                                      color: BK.card,
                                      onSelected: (value) {
                                        if (value == 'delete') {
                                          _deleteComment(i);
                                        } else if (value == 'report') {
                                          _reportComment(i);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        if (isOwner)
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                                SizedBox(width: 8),
                                                Text('Delete', style: TextStyle(color: Colors.red)),
                                              ],
                                            ),
                                          ),
                                        if (!isOwner && isPostOwner)
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                                SizedBox(width: 8),
                                                Text('Delete (as post owner)', style: TextStyle(color: Colors.red)),
                                              ],
                                            ),
                                          ),
                                        if (!isOwner && !isPostOwner)
                                          const PopupMenuItem(
                                            value: 'report',
                                            child: Row(
                                              children: [
                                                Icon(Icons.flag_outlined, size: 18, color: Colors.orange),
                                                SizedBox(width: 8),
                                                Text('Report', style: TextStyle(color: Colors.orange)),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: BK.border)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    final user = AppState.currentUser;
                    if (user != null) {
                      // Navigate to own profile (optional)
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [BK.accent, BK.pink],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: TextStyle(color: BK.text),
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Add a comment...',
                      hintStyle: TextStyle(color: BK.sub),
                      filled: true,
                      fillColor: BK.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: BK.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: BK.border),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [BK.accent, BK.pink],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.send,
                      color: Colors.white,
                      size: 18,
                    ),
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