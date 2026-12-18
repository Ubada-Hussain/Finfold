import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../state/app_controller.dart';

class SubscriptionsScreen extends StatelessWidget {
  final AppController controller;
  const SubscriptionsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Subscriptions')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _showAddSheet(context), icon: const Icon(Icons.add), label: const Text('Add subscription'),
    ),
    body: AnimatedBuilder(
      animation: controller,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
        Text('Recurring payments', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 14),
        ...controller.subscriptions.map((s) => Card(child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.autorenew)),
          title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${s.cycle} · Next ${s.nextPayment.day}/${s.nextPayment.month}/${s.nextPayment.year}'),
          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(controller.money(s.amount), style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(s.active ? 'Active' : 'Paused', style: Theme.of(context).textTheme.labelSmall),
          ]),
          onTap: () => _showSubscriptionActions(context, s),
        ))),
        if (controller.subscriptions.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Text('No subscriptions added yet.')),
        const SizedBox(height: 80),
      ]),
    ),
  );

  void _showAddSheet(BuildContext context) {
    final key = GlobalKey<FormState>();
    final name = TextEditingController();
    final amount = TextEditingController();
    String cycle = 'Monthly';
    DateTime next = DateTime.now().add(const Duration(days: 30));
    showModalBottomSheet(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) => Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Form(key: key, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('New subscription', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Service name'), validator: (v) => v == null || v.trim().isEmpty ? 'Enter a service name' : null),
          const SizedBox(height: 12),
          TextFormField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount'), validator: (v) => double.tryParse(v ?? '') == null || double.parse(v!) <= 0 ? 'Enter a valid amount' : null),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: cycle, decoration: const InputDecoration(labelText: 'Billing cycle'), items: const ['Weekly','Monthly','Yearly'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setSheetState(() => cycle = v!)),
          const SizedBox(height: 12),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Next payment'), subtitle: Text('${next.day}/${next.month}/${next.year}'), trailing: const Icon(Icons.calendar_month), onTap: () async {
            final picked = await showDatePicker(context: context, initialDate: next, firstDate: DateTime.now(), lastDate: DateTime(2100));
            if (picked != null) setSheetState(() => next = picked);
          }),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              await controller.addSubscription(FinanceSubscription(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                name: name.text.trim(), amount: double.parse(amount.text), cycle: cycle, nextPayment: next,
              ));
              if (sheetContext.mounted) Navigator.pop(sheetContext);
              name.dispose(); amount.dispose();
            },
            child: const Text('Save subscription'),
          )),
        ])),
      )),
    ));
  }

  void _showSubscriptionActions(BuildContext context, FinanceSubscription s) {
    showModalBottomSheet(context: context, showDragHandle: true, builder: (sheetContext) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      SwitchListTile(title: const Text('Subscription active'), value: s.active, onChanged: (v) async { await controller.toggleSubscription(s.id, v); if (sheetContext.mounted) Navigator.pop(sheetContext); }),
      ListTile(leading: const Icon(Icons.delete_outline, color: Colors.red), title: const Text('Delete subscription'), onTap: () async { await controller.removeSubscription(s.id); if (sheetContext.mounted) Navigator.pop(sheetContext); }),
    ])));
  }
}
