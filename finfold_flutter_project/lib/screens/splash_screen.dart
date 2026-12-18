import 'package:flutter/material.dart';
import '../state/app_controller.dart';

class SplashScreen extends StatefulWidget {
  final AppController controller;
  const SplashScreen({super.key, required this.controller});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      widget.controller.markSplashSeen();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 82, height: 82,
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(26)),
        child: const Icon(Icons.account_balance_wallet_rounded, size: 42, color: Colors.white),
      ),
      const SizedBox(height: 18),
      Text('finfold', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('A clearer view of your money'),
    ])),
  );
}