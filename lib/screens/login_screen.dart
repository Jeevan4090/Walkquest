import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:walkquest1/controllers/auth_controller.dart';
import 'package:walkquest1/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final AuthService _authService = AuthService();
  final AuthController _authController = AuthController();

  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "WalkQuest Login",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: loading ? null : login,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Login"),
            ),
            ElevatedButton(
              onPressed: loading ? null : register,
              child: const Text("Register"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> login() async {
    setState(() => loading = true);

    try {
      await _authController.login(
        _email.text.trim(),
        _password.text.trim(),
      );
      // DO NOTHING ELSE
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }

    if (!mounted) return;
    setState(() => loading = false);
  }


  Future<void> register() async {
    setState(() => loading = true);

    try {
      final email = _email.text.trim();
      final password = _password.text.trim();

      User? user = await _authController.register(email, password);

    } catch (e) {
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString() ?? "Registration failed")));
    }

    if(!mounted) return;
    setState(() => loading = false);
  }
}
