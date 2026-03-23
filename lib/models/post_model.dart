import 'package:flutter/material.dart';

class CommentModel {
  final String userId;
  final String username;
  final String text;
  final DateTime createdAt;
  int likes;
  Map<String, bool> userLikes;  // Track which users liked this comment

  CommentModel({
    required this.userId,
    required this.username,
    required this.text,
    required this.createdAt,
    this.likes = 0,
    Map<String, bool>? userLikes,
  }) : userLikes = userLikes ?? {};

  bool isLikedBy(String userId) {
    return userLikes[userId] ?? false;
  }

  void toggleLike(String userId) {
    if (isLikedBy(userId)) {
      userLikes[userId] = false;
      likes--;
    } else {
      userLikes[userId] = true;
      likes++;
    }
  }
}

class PostModel {
  final String id;
  final String userId;
  final String username;
  final String handle;
  final String game;
  final Color gameColor;
  final String content;
  final String? imageUrl;
  int likes;
  int comments;
  int shares;
  final DateTime createdAt;
  final List<CommentModel> commentList;

  // User-specific interactions (stored separately)
  Map<String, bool> userLikes = {};      // userId -> liked
  Map<String, bool> userBookmarks = {};  // userId -> bookmarked

  PostModel({
    required this.id,
    required this.userId,
    required this.username,
    required this.handle,
    required this.game,
    required this.gameColor,
    required this.content,
    this.imageUrl,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    required this.createdAt,
    List<CommentModel>? commentList,
    Map<String, bool>? userLikes,
    Map<String, bool>? userBookmarks,
  }) : commentList = commentList ?? [],
        userLikes = userLikes ?? {},
        userBookmarks = userBookmarks ?? {};

  // Check if current user liked this post
  bool isLikedBy(String userId) {
    return userLikes[userId] ?? false;
  }

  // Check if current user bookmarked this post
  bool isBookmarkedBy(String userId) {
    return userBookmarks[userId] ?? false;
  }

  // Like/unlike post for a specific user
  void toggleLike(String userId) {
    final currentlyLiked = userLikes[userId] ?? false;
    if (currentlyLiked) {
      userLikes[userId] = false;
      likes--;
    } else {
      userLikes[userId] = true;
      likes++;
    }
  }

  // Bookmark/unbookmark post for a specific user
  void toggleBookmark(String userId) {
    final currentlyBookmarked = userBookmarks[userId] ?? false;
    userBookmarks[userId] = !currentlyBookmarked;
  }

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}