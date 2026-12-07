import 'package:flutter/material.dart';
import 'auth_service.dart';

const Color authBackground = Color(0xFF0D0E20);
const Color authPanel = Color(0xFF191A31);
const Color authPurple = Color(0xFF6558D3);
const Color authCyan = Color(0xFF08B9E9);
const Color authMuted = Color(0xFF9A9BB5);

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool hidePassword = true;
  bool loadingEmail = true;

  @override
  void initState() {
    super.initState();
    loadRegisteredEmail();
  }

  Future<void> loadRegisteredEmail() async {
    final savedEmail = await AuthService.getUserEmail();

    if (!mounted) return;

    setState(() {
      emailController.text = savedEmail;
      loadingEmail = false;
    });
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Please enter your email and password.');
      return;
    }

    setState(() => loading = true);

    try {
      final success = await AuthService.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (success) {
        widget.onLoginSuccess();
      } else {
        showMessage(
          'Invalid email or password. Please check your credentials.',
        );
      }
    } catch (_) {
      if (mounted) {
        showMessage('Unable to log in. Please try again.');
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: authBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  size: 75,
                  color: authCyan,
                ),

                const SizedBox(height: 18),

                const Text(
                  'MindCare AI',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Your emotional well-being companion',
                  style: TextStyle(color: authMuted),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 40),

                _authField(
                  controller: emailController,
                  label: 'Email Address',
                  icon: Icons.email_outlined,
                ),

                const SizedBox(height: 10),

                if (loadingEmail)
                  const CircularProgressIndicator(
                    color: authCyan,
                  )
                else if (emailController.text.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Registered account: ${emailController.text}',
                      style: const TextStyle(
                        color: authMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),

                const SizedBox(height: 18),

                TextField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: _decoration(
                    'Password',
                    Icons.lock_outline,
                  ).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        hidePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: authMuted,
                      ),
                      onPressed: () {
                        setState(() {
                          hidePassword = !hidePassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                _button(
                  text: 'LOGIN',
                  loading: loading || loadingEmail,
                  onPressed: login,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Your account is stored securely on this device.',
                  style: TextStyle(
                    color: authMuted,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  final VoidCallback onRegistrationSuccess;

  const RegisterScreen({
    super.key,
    required this.onRegistrationSuccess,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool loading = false;

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirm = confirmController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirm.isEmpty) {
      showMessage('Please complete all fields.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      showMessage('Please enter a valid email address.');
      return;
    }

    if (password.length < 8) {
      showMessage(
        'Password must contain at least 8 characters.',
      );
      return;
    }

    if (password != confirm) {
      showMessage('Passwords do not match.');
      return;
    }

    setState(() => loading = true);

    try {
      await AuthService.register(
        name: name,
        email: email,
        password: password,
      );

      if (!mounted) return;

      widget.onRegistrationSuccess();
    } catch (e) {
      if (mounted) {
        showMessage(
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: authBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  size: 70,
                  color: authCyan,
                ),

                const SizedBox(height: 15),

                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Join MindCare AI',
                  style: TextStyle(color: authMuted),
                ),

                const SizedBox(height: 30),

                _authField(
                  controller: nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                ),

                const SizedBox(height: 15),

                _authField(
                  controller: emailController,
                  label: 'Email Address',
                  icon: Icons.email_outlined,
                ),

                const SizedBox(height: 15),

                _authField(
                  controller: passwordController,
                  label: 'Password (minimum 8 characters)',
                  icon: Icons.lock_outline,
                  obscure: true,
                ),

                const SizedBox(height: 15),

                _authField(
                  controller: confirmController,
                  label: 'Confirm Password',
                  icon: Icons.lock_reset,
                  obscure: true,
                ),

                const SizedBox(height: 28),

                _button(
                  text: 'CREATE ACCOUNT',
                  loading: loading,
                  onPressed: register,
                ),

                const SizedBox(height: 15),

                const Text(
                  'One local account can be registered on this device.',
                  style: TextStyle(
                    color: authMuted,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _authField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
  bool obscure = false,
}) {
  return TextField(
    controller: controller,
    obscureText: obscure,
    style: const TextStyle(color: Colors.white),
    decoration: _decoration(label, icon),
  );
}

InputDecoration _decoration(
  String label,
  IconData icon,
) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: authMuted),
    prefixIcon: Icon(icon, color: authCyan),
    filled: true,
    fillColor: authPanel,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
  );
}

Widget _button({
  required String text,
  required bool loading,
  required VoidCallback onPressed,
}) {
  return SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: authPurple,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      child: loading
          ? const CircularProgressIndicator(
              color: Colors.white,
            )
          : Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
    ),
  );
}