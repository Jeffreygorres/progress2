class UserModel {
  final String uid;
  String username;
  String handle;
  final String email;
  String bio;
  int followers;
  int following;
  int posts;
  final List<String> favoriteGames;
  List<String> followersList;
  List<String> followingList;

  UserModel({
    required this.uid,
    required this.username,
    required this.handle,
    required this.email,
    this.bio = '',
    this.followers = 0,
    this.following = 0,
    this.posts = 0,
    List<String>? favoriteGames,
    List<String>? followersList,
    List<String>? followingList,
  }) : favoriteGames = favoriteGames ?? [],
        followersList = followersList ?? [],
        followingList = followingList ?? [];

  bool isFollowing(String userId) {
    return followingList.contains(userId);
  }

  bool isFollowedBy(String userId) {
    return followersList.contains(userId);
  }

  void follow(String userId) {
    if (!followingList.contains(userId)) {
      followingList.add(userId);
      following = followingList.length;
    }
  }

  void unfollow(String userId) {
    followingList.remove(userId);
    following = followingList.length;
  }

  void addFollower(String userId) {
    if (!followersList.contains(userId)) {
      followersList.add(userId);
      followers = followersList.length;
    }
  }

  void removeFollower(String userId) {
    followersList.remove(userId);
    followers = followersList.length;
  }
}