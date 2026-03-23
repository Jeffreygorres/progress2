import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../services/app_state.dart';
import '../../models/post_model.dart';
import '../../utils/colors.dart';
import '../../widgets/post_card.dart';
import '../../widgets/theme_switcher.dart';
import '../../widgets/shared_widgets.dart';
import 'settings/settings_screen.dart';
import 'settings/edit_profile_screen.dart';
import 'followers_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;
  final VoidCallback onRefresh;
  const ProfileScreen({super.key, required this.onLogout, required this.onRefresh});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    AppState.addListener(_onUserChanged);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    AppState.removeListener(_onUserChanged);
    super.dispose();
  }

  void _onUserChanged() {
    setState(() {});
  }

  List<PostModel> get _myPosts {
    final uid = AppState.currentUser!.uid;
    return AppState.posts.where((p) => p.userId == uid).toList();
  }

  void _showFollowers() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FollowersScreen(type: 'followers'),
      ),
    );
  }

  void _showFollowing() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FollowersScreen(type: 'following'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AppState.currentUser!;
    final myPosts = _myPosts;

    return Scaffold(
      backgroundColor: BK.bg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            backgroundColor: BK.bg, pinned: true,
            title: Text('My Profile',
                style: TextStyle(color: BK.text, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: Icon(Icons.settings, size: 18, color: BK.sub),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(
                        onLogout: widget.onLogout,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  );
                },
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
                          end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(
                          color: BK.accent.withOpacity(0.4),
                          blurRadius: 20, offset: const Offset(0, 6))],
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 16),
                  Text(user.username,
                      style: TextStyle(
                          color: BK.text, fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(user.handle,
                      style: TextStyle(color: BK.sub, fontSize: 14)),
                  const SizedBox(height: 12),
                  Text(user.bio,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: BK.sub, fontSize: 14, height: 1.5)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Text('${user.posts}',
                              style: TextStyle(
                                  color: BK.text, fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                          Text('Posts',
                              style: TextStyle(color: BK.sub, fontSize: 12)),
                        ],
                      ),
                      Container(width: 1, height: 40, color: BK.border),
                      GestureDetector(
                        onTap: _showFollowers,
                        child: Column(
                          children: [
                            Text('${user.followers}',
                                style: TextStyle(
                                    color: BK.text, fontSize: 20,
                                    fontWeight: FontWeight.bold)),
                            Text('Followers',
                                style: TextStyle(color: BK.sub, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 40, color: BK.border),
                      GestureDetector(
                        onTap: _showFollowing,
                        child: Column(
                          children: [
                            Text('${user.following}',
                                style: TextStyle(
                                    color: BK.text, fontSize: 20,
                                    fontWeight: FontWeight.bold)),
                            Text('Following',
                                style: TextStyle(color: BK.sub, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final updated = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(
                              onSaved: () => setState(() {}),
                            ),
                          ),
                        );
                        if (updated == true) setState(() {});
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit Profile', style: TextStyle(fontSize: 14)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BK.accent,
                        side: BorderSide(color: BK.accent),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ThemeSwitcher(),
                  const SizedBox(height: 20),
                  Divider(color: BK.border, thickness: 1),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: TabDelegate(
              TabBar(
                controller: _tabCtrl,
                indicatorColor: BK.accent,
                labelColor: BK.accent,
                unselectedLabelColor: BK.sub,
                tabs: const [Tab(text: 'My Posts'), Tab(text: 'My Games')],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            myPosts.isEmpty
                ? EmptyState(
              icon: Icons.photo_library,
              message:
              "You haven't posted anything yet.\nTap + to share your first highlight!",
            )
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: myPosts.length,
              itemBuilder: (_, i) => PostCard(
                post: myPosts[i],
                onLike: () {
                  AppState.toggleLike(myPosts[i].id);
                  setState(() {});
                },
                onBookmark: () {
                  AppState.toggleBookmark(myPosts[i].id);
                  setState(() {});
                },
                onComment: () {},
              ),
            ),
            user.favoriteGames.isEmpty
                ? EmptyState(
              icon: FontAwesomeIcons.gamepad,
              message:
              'No games selected.\nEdit your profile to add games!',
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: user.favoriteGames.length,
              itemBuilder: (_, i) {
                final name = user.favoriteGames[i];
                final color = AppState.gameColor(name);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: BK.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.sports_esports,
                            color: color, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(name,
                            style: TextStyle(
                                color: BK.text,
                                fontWeight: FontWeight.bold)),
                      ),
                      Icon(Icons.chevron_right, color: BK.sub),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}