import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../services/app_state.dart';
import '../../utils/colors.dart';
import '../../widgets/shared_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  final VoidCallback onSaved;
  const EditProfileScreen({super.key, required this.onSaved});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _usernameCtrl;
  late TextEditingController _handleCtrl;
  late TextEditingController _bioCtrl;
  late List<String> _selectedGames;
  bool _saving = false;
  String? _error;

  final _allGames = const [
    {'name': 'Valorant', 'color': BK.val, 'icon': FontAwesomeIcons.crosshairs},
    {'name': 'Roblox', 'color': BK.rblx, 'icon': FontAwesomeIcons.cube},
    {'name': 'Minecraft', 'color': BK.mc, 'icon': FontAwesomeIcons.cubes},
    {'name': 'Crossfire', 'color': BK.cf, 'icon': FontAwesomeIcons.fire},
    {'name': 'LoL', 'color': BK.lol, 'icon': FontAwesomeIcons.shieldHalved},
  ];

  @override
  void initState() {
    super.initState();
    final user = AppState.currentUser!;
    _usernameCtrl = TextEditingController(text: user.username);
    _handleCtrl = TextEditingController(text: user.handle);
    _bioCtrl = TextEditingController(text: user.bio);
    _selectedGames = List.from(user.favoriteGames);
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _handleCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _save() async {
    final username = _usernameCtrl.text.trim();
    final handle = _handleCtrl.text.trim();
    final bio = _bioCtrl.text.trim();

    if (username.isEmpty) {
      setState(() => _error = 'Display name cannot be empty.');
      return;
    }
    if (handle.isEmpty || !handle.startsWith('@')) {
      setState(() => _error = 'Handle must start with @');
      return;
    }

    setState(() { _saving = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 350));

    final user = AppState.currentUser!;
    user.username = username;
    user.handle = handle;
    user.bio = bio.isEmpty ? user.bio : bio;
    user.favoriteGames
      ..clear()
      ..addAll(_selectedGames);

    widget.onSaved();
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BK.bg,
      appBar: AppBar(
        backgroundColor: BK.bg,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: BK.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: BK.border),
            ),
            child: Icon(Icons.arrow_back_ios_new, color: BK.sub, size: 16),
          ),
        ),
        title: Text('Edit Profile',
            style: TextStyle(color: BK.text, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                          colors: [BK.accent, BK.pink],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                      boxShadow: [BoxShadow(
                          color: BK.accent.withOpacity(0.4),
                          blurRadius: 20, offset: const Offset(0, 6))],
                    ),
                    child: const Icon(Icons.person,
                        color: Colors.white, size: 38),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: BK.surface, shape: BoxShape.circle,
                        border: Border.all(color: BK.bg, width: 2)),
                    child: Icon(Icons.camera_alt, color: BK.accent, size: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            const Label('Display Name'),
            Field(
              controller: _usernameCtrl,
              hint: 'Your gamer name',
              icon: Icons.person,
            ),
            const SizedBox(height: 16),

            const Label('Handle'),
            Field(
              controller: _handleCtrl,
              hint: '@yourtag',
              icon: Icons.alternate_email,
              onChanged: (v) {
                if (!v.startsWith('@')) {
                  _handleCtrl.text = '@${v.replaceAll('@', '')}';
                  _handleCtrl.selection = TextSelection.fromPosition(
                      TextPosition(offset: _handleCtrl.text.length));
                }
              },
            ),
            const SizedBox(height: 16),

            const Label('Bio'),
            TextField(
              controller: _bioCtrl,
              maxLines: 3,
              maxLength: 150,
              style: TextStyle(color: BK.text, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Tell the community about yourself 🎮',
                hintStyle: TextStyle(color: BK.sub),
                counterStyle: TextStyle(color: BK.sub),
                filled: true, fillColor: BK.card,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: BK.border)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: BK.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: BK.accent)),
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 20),

            GradientButton(
              label: 'Save Changes',
              loading: _saving,
              onTap: _save,
            ),
            const SizedBox(height: 28),

            Text('Favourite Games',
                style: TextStyle(
                    color: BK.text, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Tap to add or remove games',
                style: TextStyle(color: BK.sub, fontSize: 12)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _allGames.map((g) {
                final name = g['name'] as String;
                final color = g['color'] as Color;
                final selected = _selectedGames.contains(name);
                return GestureDetector(
                  onTap: () => setState(() {
                    selected
                        ? _selectedGames.remove(name)
                        : _selectedGames.add(name);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: selected ? color.withOpacity(0.2) : BK.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? color : BK.border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(g['icon'] as IconData,
                            color: selected ? color : BK.sub, size: 13),
                        const SizedBox(width: 7),
                        Text(name,
                            style: TextStyle(
                              color: selected ? color : BK.sub,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            )),
                        if (selected) ...[
                          const SizedBox(width: 5),
                          Icon(Icons.check_circle,
                              color: color, size: 13),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            if (_error != null) ...[
              const SizedBox(height: 16),
              ErrorBox(_error!),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}