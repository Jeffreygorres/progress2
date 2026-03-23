import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../utils/colors.dart';

class AppState {
  static UserModel? _currentUser;
  static UserModel? get currentUser => _currentUser;
  static set currentUser(UserModel? user) {
    _currentUser = user;
    _notifyListeners();
  }

  static final List<UserModel> _users = [];
  static final List<PostModel> _posts = [];
  static List<PostModel> get posts => _posts;

  static final List<VoidCallback> _listeners = [];

  static Color gameColor(String game) {
    switch (game) {
      case 'Valorant': return BK.val;
      case 'Roblox': return BK.rblx;
      case 'Minecraft': return BK.mc;
      case 'Crossfire': return BK.cf;
      case 'LoL': return BK.lol;
      default: return BK.accent;
    }
  }

  static void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  static void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  static void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  static String? register({
    required String username,
    required String handle,
    required String email,
    required String password,
    required List<String> favoriteGames,
  }) {
    if (username.trim().isEmpty) return 'Username is required.';
    if (handle.trim().isEmpty) return 'Handle is required.';
    if (!handle.startsWith('@')) return 'Handle must start with @';
    if (email.trim().isEmpty || !email.contains('@')) return 'Enter a valid email.';
    if (password.length < 6) return 'Password must be at least 6 characters.';
    if (_users.any((u) => u.email.toLowerCase() == email.trim().toLowerCase())) {
      return 'Email already registered.';
    }
    if (_users.any((u) => u.handle.toLowerCase() == handle.trim().toLowerCase())) {
      return 'Handle already taken.';
    }
    final user = UserModel(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username.trim(),
      handle: handle.trim(),
      email: email.trim(),
      bio: 'New to BLYNK! 🎮',
      favoriteGames: favoriteGames,
    );
    _users.add(user);
    _currentUser = user;
    _notifyListeners();
    return null;
  }

  static String? login({required String email, required String password}) {
    if (email.trim().isEmpty) return 'Email is required.';
    if (password.isEmpty) return 'Password is required.';
    if (password.length < 6) return 'Incorrect password.';
    try {
      final user = _users.firstWhere(
            (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      );
      _currentUser = user;
      _notifyListeners();
      return null;
    } catch (_) {
      return 'No account found with that email.';
    }
  }

  static void logout() {
    _currentUser = null;
    _notifyListeners();
  }

  static List<UserModel> get otherUsers =>
      _users.where((u) => u.uid != _currentUser?.uid).toList();

  static void switchTo(UserModel user) {
    _currentUser = user;
    _notifyListeners();
  }

  static PostModel createPost({
    required String game,
    required String content,
    String? imageUrl,
  }) {
    final user = _currentUser!;
    final post = PostModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: user.uid,
      username: user.username,
      handle: user.handle,
      game: game,
      gameColor: gameColor(game),
      content: content,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );
    _posts.insert(0, post);
    user.posts++;
    _notifyListeners();
    return post;
  }

  static List<UserModel> getAllUsers() {
    return List.from(_users);
  }

  static UserModel? getUserById(String uid) {
    try {
      return _users.firstWhere((u) => u.uid == uid);
    } catch (_) {
      return null;
    }
  }

  static UserModel? getUserByHandle(String handle) {
    try {
      return _users.firstWhere((u) => u.handle.toLowerCase() == handle.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  static void updateUser(UserModel updatedUser) {
    final index = _users.indexWhere((u) => u.uid == updatedUser.uid);
    if (index != -1) {
      _users[index] = updatedUser;
      if (_currentUser?.uid == updatedUser.uid) {
        _currentUser = updatedUser;
      }
      _notifyListeners();
    }
  }

  // Follow/Unfollow methods
  static void followUser(String userIdToFollow) {
    final currentUserObj = _currentUser;
    final userToFollow = getUserById(userIdToFollow);

    if (currentUserObj == null || userToFollow == null) return;
    if (currentUserObj.uid == userIdToFollow) return;

    if (!currentUserObj.isFollowing(userIdToFollow)) {
      currentUserObj.follow(userIdToFollow);
      userToFollow.addFollower(currentUserObj.uid);
      updateUser(currentUserObj);
      updateUser(userToFollow);
    }
  }

  static void unfollowUser(String userIdToUnfollow) {
    final currentUserObj = _currentUser;
    final userToUnfollow = getUserById(userIdToUnfollow);

    if (currentUserObj == null || userToUnfollow == null) return;

    if (currentUserObj.isFollowing(userIdToUnfollow)) {
      currentUserObj.unfollow(userIdToUnfollow);
      userToUnfollow.removeFollower(currentUserObj.uid);
      updateUser(currentUserObj);
      updateUser(userToUnfollow);
    }
  }

  static bool isFollowing(String userId) {
    return _currentUser?.isFollowing(userId) ?? false;
  }

  static int getFollowersCount(String userId) {
    final user = getUserById(userId);
    return user?.followers ?? 0;
  }

  static int getFollowingCount(String userId) {
    final user = getUserById(userId);
    return user?.following ?? 0;
  }

  static List<UserModel> getFollowingUsers() {
    if (_currentUser == null) return [];
    return _currentUser!.followingList
        .map((uid) => getUserById(uid))
        .where((user) => user != null)
        .cast<UserModel>()
        .toList();
  }

  static List<UserModel> getFollowers() {
    if (_currentUser == null) return [];
    return _currentUser!.followersList
        .map((uid) => getUserById(uid))
        .where((user) => user != null)
        .cast<UserModel>()
        .toList();
  }

  // Like/Unlike methods for current user
  static void toggleLike(String postId) {
    final post = _posts.firstWhere((p) => p.id == postId);
    final currentUserId = _currentUser?.uid;
    if (currentUserId != null) {
      post.toggleLike(currentUserId);
      _notifyListeners();
    }
  }

  static bool isPostLiked(String postId) {
    final post = _posts.firstWhere((p) => p.id == postId);
    final currentUserId = _currentUser?.uid;
    if (currentUserId != null) {
      return post.isLikedBy(currentUserId);
    }
    return false;
  }

  // Bookmark methods for current user
  static void toggleBookmark(String postId) {
    final post = _posts.firstWhere((p) => p.id == postId);
    final currentUserId = _currentUser?.uid;
    if (currentUserId != null) {
      post.toggleBookmark(currentUserId);
      _notifyListeners();
    }
  }

  static bool isPostBookmarked(String postId) {
    final post = _posts.firstWhere((p) => p.id == postId);
    final currentUserId = _currentUser?.uid;
    if (currentUserId != null) {
      return post.isBookmarkedBy(currentUserId);
    }
    return false;
  }
}