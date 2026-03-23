import 'package:flutter/material.dart';
import '../services/theme_manager.dart';
import '../utils/colors.dart';

class ThemeSwitcher extends StatefulWidget {
  const ThemeSwitcher({super.key});
  @override
  State<ThemeSwitcher> createState() => _ThemeSwitcherState();
}

class _ThemeSwitcherState extends State<ThemeSwitcher> {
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

  @override
  Widget build(BuildContext context) {
    final current = ThemeManager().mode;

    final themes = [
      {'mode': BlynkThemeMode.defaultDark, 'label': 'Default', 'emoji': '🌑', 'color': const Color(0xFF4F8EF7)},
      {'mode': BlynkThemeMode.light, 'label': 'Light', 'emoji': '☀️', 'color': const Color(0xFF3A7BF0)},
      {'mode': BlynkThemeMode.gamer, 'label': 'Gamer', 'emoji': '🎮', 'color': const Color(0xFF00FF87)},
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Theme',
              style: TextStyle(color: BK.text, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: themes.map((t) {
              final isActive = current == t['mode'];
              final color = t['color'] as Color;
              return Expanded(
                child: GestureDetector(
                  onTap: () => ThemeManager().setTheme(t['mode'] as BlynkThemeMode),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isActive ? color.withOpacity(0.18) : BK.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isActive ? color : BK.border,
                        width: isActive ? 1.8 : 1,
                      ),
                      boxShadow: isActive
                          ? [BoxShadow(
                          color: color.withOpacity(0.25),
                          blurRadius: 10, offset: const Offset(0, 4))]
                          : [],
                    ),
                    child: Column(
                      children: [
                        Text(t['emoji'] as String, style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 6),
                        Text(t['label'] as String,
                            style: TextStyle(
                              color: isActive ? color : BK.sub,
                              fontSize: 12,
                              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                            )),
                        if (isActive) ...[
                          const SizedBox(height: 4),
                          Container(
                            width: 6, height: 6,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}