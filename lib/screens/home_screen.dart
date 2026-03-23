import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../services/app_state.dart';
import '../../models/post_model.dart';
import '../../utils/colors.dart';
import '../../widgets/post_card.dart';
import '../../widgets/shared_widgets.dart';
import 'comments_sheet.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onRefresh;
  const HomeScreen({super.key, required this.onRefresh});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filter = 'All';

  final _filterDefs = const [
    {'name': 'All', 'color': BK.val},
    {'name': 'Valorant', 'color': BK.val},
    {'name': 'Roblox', 'color': BK.rblx},
    {'name': 'Minecraft', 'color': BK.mc},
    {'name': 'Crossfire', 'color': BK.cf},
    {'name': 'LoL', 'color': BK.lol},
  ];

  List<PostModel> get _displayed => _filter == 'All'
      ? AppState.posts
      : AppState.posts.where((p) => p.game == _filter).toList();

  void _showComments(PostModel post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: BK.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => CommentsSheet(post: post, onChanged: () => setState(() {})),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posts = _displayed;
    return Scaffold(
      backgroundColor: BK.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: BK.bg,
            pinned: true,
            title: ShaderMask(
              shaderCallback: (b) => LinearGradient(
                  colors: [BK.accent, BK.cyan])
                  .createShader(b),
              child: const Text('BLYNK',
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w900,
                      letterSpacing: 2, color: Colors.white)),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _filterDefs.map((f) {
                  final active = _filter == f['name'];
                  final color = f['color'] as Color;
                  return GestureDetector(
                    onTap: () => setState(() => _filter = f['name'] as String),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: active ? color : BK.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: active ? color : BK.border),
                      ),
                      child: Center(
                        child: Text(f['name'] as String,
                            style: TextStyle(
                              color: active ? Colors.white : BK.sub,
                              fontSize: 13,
                              fontWeight: active ? FontWeight.bold : FontWeight.normal,
                            )),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          posts.isEmpty
              ? SliverFillRemaining(child: EmptyState(
            icon: FontAwesomeIcons.gamepad,
            message: _filter == 'All'
                ? 'No posts yet!\nBe the first to post a highlight 🎮'
                : 'No $_filter posts yet.\nBe the first!',
          ))
              : SliverList(
            delegate: SliverChildBuilderDelegate(
                  (_, i) => PostCard(
                post: posts[i],
                onLike: () {
                  AppState.toggleLike(posts[i].id);
                  setState(() {});
                },
                onBookmark: () {
                  AppState.toggleBookmark(posts[i].id);
                  setState(() {});
                },
                onComment: () => _showComments(posts[i]),
              ),
              childCount: posts.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}