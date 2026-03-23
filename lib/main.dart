import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/theme_manager.dart';
import 'services/app_state.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/main_screen.dart';
import 'utils/colors.dart';  // Add this line

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const BlynkApp());
}

class BlynkApp extends StatefulWidget {
  const BlynkApp({super.key});
  @override
  State<BlynkApp> createState() => _BlynkAppState();
}

class _BlynkAppState extends State<BlynkApp> {
  @override
  void initState() {
    super.initState();
    ThemeManager().addListener(_onThemeChanged);
  }

  void _onThemeChanged() => setState(() {});

  @override
  void dispose() {
    ThemeManager().removeListener(_onThemeChanged);
    super.dispose();
  }

  ThemeData _buildMaterialTheme() {
    final isDark = ThemeManager().mode != BlynkThemeMode.light;
    return (isDark ? ThemeData.dark() : ThemeData.light()).copyWith(
      scaffoldBackgroundColor: BK.bg,
      colorScheme: (isDark ? const ColorScheme.dark() : const ColorScheme.light())
          .copyWith(primary: BK.accent),
      dialogBackgroundColor: BK.card,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _buildMaterialTheme(),
      home: AppState.currentUser == null
          ? AuthGate(onAuthChanged: () => setState(() {}))
          : MainScreen(onLogout: () => setState(() {})),
    );
  }
}