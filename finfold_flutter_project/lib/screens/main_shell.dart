import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import 'home_screen.dart';
import 'activity_screen.dart';
import 'add_transaction_screen.dart';
import 'budgets_screen.dart';
import 'more_screen.dart';

class MainShell extends StatelessWidget {
  final AppController controller;
  const MainShell({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(controller: controller),
      ActivityScreen(controller: controller),
      const SizedBox.shrink(),
      BudgetsScreen(controller: controller),
      MoreScreen(controller: controller),
    ];
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => Scaffold(
        body: SafeArea(child: IndexedStack(index: controller.selectedTab, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.selectedTab,
          onDestinationSelected: (i) {
            if (i == 2) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(controller: controller)));
            } else {
              controller.setTab(i);
            }
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Activity'),
            NavigationDestination(icon: Icon(Icons.add_circle, size: 30), label: 'Add'),
            NavigationDestination(icon: Icon(Icons.pie_chart_outline), selectedIcon: Icon(Icons.pie_chart), label: 'Budgets'),
            NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'More'),
          ],
        ),
      ),
    );
  }
}
