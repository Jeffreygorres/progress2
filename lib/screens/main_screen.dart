import 'package:flutter/material.dart';
import '../services/theme_manager.dart';
import '../utils/colors.dart';
import '../widgets/chat_floating_button.dart';
import 'home_screen.dart';
import 'explore_screen.dart';
import 'post_screen.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const MainScreen({super.key, required this.onLogout});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    ThemeManager().addListener(_rebuild);
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    ThemeManager().removeListener(_rebuild);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onRefresh: _refresh),
      ExploreScreen(), // Removed const
      PostScreen(onPosted: _refresh),
      const LeaderboardScreen(),
      ProfileScreen(onLogout: widget.onLogout, onRefresh: _refresh),
    ];
    return Scaffold(
      backgroundColor: BK.bg,
      body: Stack(
        children: [
          pages[_tab],
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 70,
            left: 16,
            child: const ChatFloatingButton(),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        current: _tab,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.current, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BK.surface,
        border: Border(top: BorderSide(color: BK.border, width: 1)),
      ),
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 4, top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.home, index: 0, current: current, onTap: onTap),
          _NavItem(icon: Icons.search, index: 1, current: current, onTap: onTap),
          _NavItem(icon: Icons.add_circle, index: 2, current: current, onTap: onTap, isCenter: true),
          _NavItem(icon: Icons.emoji_events, index: 3, current: current, onTap: onTap),
          _NavItem(icon: Icons.person, index: 4, current: current, onTap: onTap),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final int index, current;
  final ValueChanged<int> onTap;
  final bool isCenter;
  const _NavItem({
    required this.icon, required this.index,
    required this.current, required this.onTap, this.isCenter = false,
  });
  @override
  Widget build(BuildContext context) {
    final active = index == current;
    if (isCenter) {
      return GestureDetector(
        onTap: () => onTap(index),
        child: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [BK.accent, BK.pink],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(
                color: BK.accent.withOpacity(0.4),
                blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 24),
        ),
      );
    }
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? BK.accentGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: active ? BK.accent : BK.sub),
      ),
    );
  }
}