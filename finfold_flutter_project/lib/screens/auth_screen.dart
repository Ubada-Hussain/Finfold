import 'package:flutter/material.dart';
import '../state/app_controller.dart';

class AuthScreen extends StatefulWidget {
  final AppController controller;
  const AuthScreen({super.key, required this.controller});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool signup = true;
  bool showPassword = false;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Form(key: _key, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 58, height: 58,
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 28),
          Text(signup ? 'Start with a fresh view.' : 'Welcome back.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(signup ? 'Create your Finfold account to keep your money in focus.' : 'Sign in to pick up where you left off.'),
          const SizedBox(height: 28),
          if (signup) ...[
            TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Your name', prefixIcon: Icon(Icons.person_outline)), validator: (v) => signup && (v == null || v.trim().length < 2) ? 'Enter your name' : null),
            const SizedBox(height: 14),
          ],
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.email_outlined)), validator: (v) => v != null && RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim()) ? null : 'Enter a valid email'),
          const SizedBox(height: 14),
          TextFormField(controller: _password, obscureText: !showPassword, decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => showPassword = !showPassword))), validator: (v) => v != null && v.length >= 6 ? null : 'Use at least 6 characters'),
          const SizedBox(height: 22),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: () async {
              if (!_key.currentState!.validate()) return;
              await widget.controller.login(_name.text, _email.text);
            },
            child: Text(signup ? 'Create account' : 'Sign in'),
          )),
          const SizedBox(height: 12),
          Center(child: TextButton(onPressed: () => setState(() => signup = !signup), child: Text(signup ? 'Already have an account? Sign in' : 'New to Finfold? Create an account'))),
          const SizedBox(height: 8),
          const Center(child: Text('Demo UI · Authentication is local only', style: TextStyle(fontSize: 12, color: Colors.grey))),
        ])),
      ),
    ))),
  );
}
