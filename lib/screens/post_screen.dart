import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/app_state.dart';
import '../utils/colors.dart';

class PostScreen extends StatefulWidget {
  final VoidCallback onPosted;
  const PostScreen({super.key, required this.onPosted});
  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final _captionCtrl = TextEditingController();
  String _game = 'Valorant';
  bool _posted = false;

  final _games = const [
    {'name': 'Valorant', 'color': BK.val, 'icon': FontAwesomeIcons.crosshairs},
    {'name': 'Roblox', 'color': BK.rblx, 'icon': FontAwesomeIcons.cube},
    {'name': 'Minecraft', 'color': BK.mc, 'icon': FontAwesomeIcons.cubes},
    {'name': 'Crossfire', 'color': BK.cf, 'icon': FontAwesomeIcons.fire},
    {'name': 'LoL', 'color': BK.lol, 'icon': FontAwesomeIcons.shieldHalved},
  ];

  Color get _gameColor =>
      _games.firstWhere((g) => g['name'] == _game)['color'] as Color;

  void _post() {
    final text = _captionCtrl.text.trim();
    if (text.isEmpty) return;
    AppState.createPost(game: _game, content: text);
    setState(() { _posted = true; _captionCtrl.clear(); });
    widget.onPosted();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: BK.card,
      content: Row(children: [
        const Icon(Icons.check_circle, color: BK.success),
        const SizedBox(width: 10),
        Text('Posted to #$_game! 🎮',
            style: TextStyle(color: BK.text)),
      ]),
    ));
    Future.delayed(const Duration(seconds: 2),
            () => setState(() => _posted = false));
  }

  @override
  Widget build(BuildContext context) {
    final user = AppState.currentUser!;
    return Scaffold(
      backgroundColor: BK.bg,
      appBar: AppBar(
        backgroundColor: BK.bg,
        title: Text('Create Post',
            style: TextStyle(color: BK.text, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _post,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [BK.accent, BK.pink],
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Post',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [
                      _gameColor.withOpacity(0.8),
                      _gameColor.withOpacity(0.3),
                    ]),
                  ),
                  child: const Icon(Icons.person,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.username,
                        style: TextStyle(
                            color: BK.text, fontWeight: FontWeight.bold)),
                    Text(user.handle,
                        style: TextStyle(color: BK.sub, fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _captionCtrl,
              maxLines: 5,
              style: TextStyle(color: BK.text, fontSize: 16),
              decoration: InputDecoration(
                hintText: "What's your highlight? 🎮",
                hintStyle: TextStyle(color: BK.sub, fontSize: 15),
                filled: true, fillColor: BK.card,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: BK.border)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: BK.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: _gameColor)),
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: BK.card,
                  content: Text('Connect Firebase Storage to enable media uploads.',
                      style: TextStyle(color: BK.text)),
                ),
              ),
              child: Container(
                height: 130, width: double.infinity,
                decoration: BoxDecoration(
                  color: BK.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _gameColor.withOpacity(0.3)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_library,
                        size: 30, color: _gameColor.withOpacity(0.6)),
                    const SizedBox(height: 8),
                    Text('Add photo or video',
                        style: TextStyle(
                            color: _gameColor.withOpacity(0.9),
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('Requires Firebase Storage',
                        style: TextStyle(color: BK.sub, fontSize: 11)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Tag your game',
                style: TextStyle(
                    color: BK.text, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10, runSpacing: 10,
              children: _games.map((g) {
                final isSelected = _game == g['name'];
                final color = g['color'] as Color;
                return GestureDetector(
                  onTap: () => setState(() => _game = g['name'] as String),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? color.withOpacity(0.2) : BK.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: isSelected ? color : BK.border,
                          width: isSelected ? 1.5 : 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(g['icon'] as IconData,
                            color: isSelected ? color : BK.sub, size: 14),
                        const SizedBox(width: 8),
                        Text(g['name'] as String,
                            style: TextStyle(
                              color: isSelected ? color : BK.sub,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            )),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_posted) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: BK.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: BK.success.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: BK.success),
                    const SizedBox(width: 12),
                    Text('Your highlight is live! 🎉',
                        style: TextStyle(
                            color: BK.text, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}