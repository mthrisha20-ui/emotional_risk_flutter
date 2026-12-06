import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'auth_screens.dart';

class AuthGate extends StatefulWidget {
  final Widget child;

  const AuthGate({
    super.key,
    required this.child,
  });

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool loading = true;
  bool loggedIn = false;
  bool registered = false;

  @override
  void initState() {
    super.initState();
    checkAuthentication();
  }

  Future<void> checkAuthentication() async {
    final accountExists = await AuthService.isRegistered();
    final sessionActive = await AuthService.isLoggedIn();

    if (!mounted) return;

    setState(() {
      registered = accountExists;
      loggedIn = accountExists && sessionActive;
      loading = false;
    });
  }

  void onLoginSuccess() {
    setState(() {
      loggedIn = true;
      registered = true;
    });
  }

  void onRegistrationSuccess() {
    setState(() {
      loggedIn = true;
      registered = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0E20),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6558D3),
          ),
        ),
      );
    }

    if (loggedIn) {
      return widget.child;
    }

    return registered
        ? LoginScreen(
            onLoginSuccess: onLoginSuccess,
          )
        : RegisterScreen(
            onRegistrationSuccess: onRegistrationSuccess,
          );
  }
}