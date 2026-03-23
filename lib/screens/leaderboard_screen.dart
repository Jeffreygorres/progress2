import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../services/app_state.dart';
import '../../utils/colors.dart';
import '../../widgets/shared_widgets.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  String _game = 'Valorant';
  late AnimationController _animCtrl;

  final _tabs = const [
    {'name': 'Valorant', 'color': BK.val, 'icon': FontAwesomeIcons.crosshairs},
    {'name': 'Roblox', 'color': BK.rblx, 'icon': FontAwesomeIcons.cube},
    {'name': 'Minecraft', 'color': BK.mc, 'icon': FontAwesomeIcons.cubes},
    {'name': 'Crossfire', 'color': BK.cf, 'icon': FontAwesomeIcons.fire},
    {'name': 'LoL', 'color': BK.lol, 'icon': FontAwesomeIcons.shieldHalved},
  ];

  Color get _color =>
      _tabs.firstWhere((t) => t['name'] == _game)['color'] as Color;

  List<Map<String, dynamic>> get _entries {
    final gamePosts = AppState.posts.where((p) => p.game == _game).toList();
    final Map<String, Map<String, dynamic>> byUser = {};
    for (final p in gamePosts) {
      byUser.putIfAbsent(p.userId, () => {
        'username': p.username,
        'handle': p.handle,
        'posts': 0,
        'totalLikes': 0,
      });
      byUser[p.userId]!['posts'] = (byUser[p.userId]!['posts'] as int) + 1;
      byUser[p.userId]!['totalLikes'] =
          (byUser[p.userId]!['totalLikes'] as int) + p.likes;
    }
    final list = byUser.values.toList();
    list.sort((a, b) =>
        (b['totalLikes'] as int).compareTo(a['totalLikes'] as int));
    return list;
  }

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500))
      ..forward();
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return Scaffold(
      backgroundColor: BK.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: BK.bg, pinned: true,
            title: Text('Leaderboard',
                style: TextStyle(
                    color: BK.text, fontWeight: FontWeight.bold, fontSize: 20)),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _tabs.length,
                itemBuilder: (_, i) {
                  final t = _tabs[i];
                  final active = _game == t['name'];
                  final color = t['color'] as Color;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _game = t['name'] as String);
                      _animCtrl.forward(from: 0);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? color.withOpacity(0.2) : BK.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: active ? color : BK.border,
                            width: active ? 1.5 : 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(t['icon'] as IconData,
                              color: active ? color : BK.sub, size: 13),
                          const SizedBox(width: 6),
                          Text(t['name'] as String,
                              style: TextStyle(
                                color: active ? color : BK.sub,
                                fontWeight: active
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 13,
                              )),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          entries.isEmpty
              ? SliverFillRemaining(
            child: EmptyState(
              icon: FontAwesomeIcons.trophy,
              message: 'No $_game posts yet.\nPost a highlight to appear here! 🏆',
            ),
          )
              : SliverList(
            delegate: SliverChildBuilderDelegate(
                  (_, i) {
                final e = entries[i];
                final rank = i + 1;
                final medal = rank == 1
                    ? '🥇' : rank == 2 ? '🥈' : rank == 3 ? '🥉' : '';
                return AnimatedBuilder(
                  animation: _animCtrl,
                  builder: (_, __) => Transform.translate(
                    offset: Offset(0, 20 * (1 - _animCtrl.value)),
                    child: Opacity(
                      opacity: _animCtrl.value,
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: rank <= 3
                              ? _color.withOpacity(0.08) : BK.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: rank <= 3
                                  ? _color.withOpacity(0.3) : BK.border),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 40,
                              child: Text(
                                medal.isNotEmpty ? medal : '#$rank',
                                style: TextStyle(
                                  color: _color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: medal.isNotEmpty ? 20 : 14,
                                ),
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(Icons.person, size: 20, color: _color),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e['username'] as String,
                                      style: TextStyle(
                                          color: BK.text,
                                          fontWeight: FontWeight.bold)),
                                  Text(e['handle'] as String,
                                      style: TextStyle(
                                          color: BK.sub, fontSize: 12)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${e['totalLikes']} ❤️',
                                    style: TextStyle(
                                        color: _color,
                                        fontWeight: FontWeight.bold)),
                                Text('${e['posts']} post(s)',
                                    style: TextStyle(
                                        color: BK.sub, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
              childCount: entries.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}