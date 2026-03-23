import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AuthGate extends StatefulWidget {
  final VoidCallback onAuthChanged;
  const AuthGate({super.key, required this.onAuthChanged});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _showLogin = true;

  @override
  Widget build(BuildContext context) {
    return _showLogin
        ? LoginScreen(
      onLogin: widget.onAuthChanged,
      onGoRegister: () => setState(() => _showLogin = false),
    )
        : RegisterScreen(
      onRegister: widget.onAuthChanged,
      onGoLogin: () => setState(() => _showLogin = true),
    );
  }
}