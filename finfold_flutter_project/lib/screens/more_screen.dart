import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import 'subscriptions_screen.dart';
import 'auth_screen.dart';

class MoreScreen extends StatelessWidget {
  final AppController controller;
  const MoreScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('More', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
    const SizedBox(height: 5),
    const Text('Preferences and account settings.'),
    const SizedBox(height: 18),
    Card(child: ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person)),
      title: Text(controller.userName.isEmpty ? 'Your profile' : controller.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(controller.email),
      trailing: const Icon(Icons.edit_outlined),
      onTap: () => _editProfile(context),
    )),
    const SizedBox(height: 12),
    Card(child: Column(children: [
      SwitchListTile(
        secondary: const Icon(Icons.dark_mode_outlined),
        title: const Text('Dark theme'),
        subtitle: const Text('Switch between light and dark appearance'),
        value: controller.isDark,
        onChanged: controller.setTheme,
      ),
      const Divider(height: 1),
      SwitchListTile(
        secondary: const Icon(Icons.visibility_off_outlined),
        title: const Text('Hide amounts'),
        subtitle: const Text('Mask money values across the app'),
        value: controller.hideAmounts,
        onChanged: controller.setHideAmounts,
      ),
      const Divider(height: 1),
      ListTile(
        leading: const Icon(Icons.currency_exchange),
        title: const Text('Currency'),
        subtitle: Text(controller.currency),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _currencyPicker(context),
      ),
    ])),
    const SizedBox(height: 12),
    Card(child: Column(children: [
      ListTile(
        leading: const Icon(Icons.autorenew),
        title: const Text('Subscriptions'),
        subtitle: const Text('Manage recurring payments'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubscriptionsScreen(controller: controller))),
      ),
      const Divider(height: 1),
      ListTile(
        leading: const Icon(Icons.restart_alt, color: Colors.deepOrange),
        title: const Text('Clear personal data'),
        subtitle: const Text('Remove transactions, budgets and subscriptions from this session'),
        onTap: () => _confirmReset(context),
      ),
      const Divider(height: 1),
      ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: const Text('Log out'),
        onTap: () async {
          await controller.logout();
          if (context.mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => AuthScreen(controller: controller)), (_) => false);
        },
      ),
    ])),
    const SizedBox(height: 20),
    const Center(child: Text('Finfold · Personal finance, made clearer', style: TextStyle(color: Colors.grey, fontSize: 12))),
  ]);

  void _editProfile(BuildContext context) {
    final name = TextEditingController(text: controller.userName);
    final email = TextEditingController(text: controller.email);
    showDialog(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Edit profile'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Full name')),
        const SizedBox(height: 10),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          if (name.text.trim().isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email.text.trim())) return;
          controller.updateProfile(name.text, email.text);
          Navigator.pop(dialogContext);
          name.dispose();
          email.dispose();
        }, child: const Text('Save changes')),
      ],
    ));
  }

  void _currencyPicker(BuildContext context) {
    showModalBottomSheet(context: context, showDragHandle: true, builder: (sheetContext) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const ListTile(title: Text('Choose currency', style: TextStyle(fontWeight: FontWeight.bold))),
      ...['PKR','USD','GBP','AED'].map((c) => RadioListTile<String>(
        title: Text(c), value: c, groupValue: controller.currency,
        onChanged: (v) { controller.setCurrency(v!); Navigator.pop(sheetContext); },
      )),
    ])));
  }

  void _confirmReset(BuildContext context) {
    showDialog(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Clear personal data?'),
      content: const Text('This removes all transactions, budgets and subscriptions from the current session. This cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: () async { await controller.resetData(); if (dialogContext.mounted) Navigator.pop(dialogContext); }, child: const Text('Clear data')),
      ],
    ));
  }
}
