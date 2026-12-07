import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'auth_screens.dart';
import 'welcome_screen.dart';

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
  bool showWelcome = false;

  @override
  void initState() {
    super.initState();
    checkAuthentication();
  }

  Future<void> checkAuthentication() async {
    final accountExists = await AuthService.isRegistered();

    if (!mounted) return;

    setState(() {
      registered = accountExists;

      // Always require login when the app starts.
      loggedIn = false;

      // Show welcome only for a new user.
      showWelcome = !accountExists;

      loading = false;
    });

    // Clear the previous active session.
    await AuthService.logout();
  }

  void onGetStarted() {
    setState(() {
      showWelcome = false;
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
        backgroundColor: Color(0xFFF8F7FF),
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

    if (showWelcome) {
      return WelcomeScreen(
        onGetStarted: onGetStarted,
      );
    }

    if (registered) {
      return LoginScreen(
        onLoginSuccess: onLoginSuccess,
      );
    }

    return RegisterScreen(
      onRegistrationSuccess: onRegistrationSuccess,
    );
  }
}