import 'package:flutter/material.dart';
import '../state/app_controller.dart';

class BudgetsScreen extends StatelessWidget {
  final AppController controller;
  const BudgetsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = [Colors.deepOrange, Colors.green, Colors.amber, Colors.purple, Colors.blue, Colors.pink];
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Expanded(child: Text('Budgets', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900))),
          FilledButton.icon(onPressed: () => _addBudget(context), icon: const Icon(Icons.add), label: const Text('Add')),
        ]),
        const SizedBox(height: 5),
        const Text('Set a monthly limit for each spending category.'),
        const SizedBox(height: 18),
        if (controller.budgets.isEmpty)
          const Padding(padding: EdgeInsets.symmetric(vertical: 42), child: Center(child: Text('No budgets yet. Add a category and set your monthly limit.')))
        else
          ...controller.budgets.entries.toList().asMap().entries.map((entry) {
            final category = entry.value.key;
            final limit = entry.value.value;
            final spent = controller.spentIn(category);
            final progress = limit <= 0 ? 0.0 : (spent / limit).clamp(0.0, 1.0);
            return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 17, backgroundColor: colors[entry.key % colors.length].withOpacity(.14), child: Icon(Icons.wallet, size: 17, color: colors[entry.key % colors.length])),
                const SizedBox(width: 10),
                Expanded(child: Text(category, style: const TextStyle(fontWeight: FontWeight.bold))),
                Text(controller.money(limit), style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(tooltip: 'Remove budget', onPressed: () => controller.setBudget(category, 0), icon: const Icon(Icons.delete_outline, size: 19)),
              ]),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress, minHeight: 8, borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: 7),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Spent ${controller.money(spent)}', style: Theme.of(context).textTheme.bodySmall),
                Text('${(progress * 100).round()}%', style: Theme.of(context).textTheme.bodySmall),
              ]),
              Slider(value: limit.clamp(1000, 50000).toDouble(), min: 1000, max: 50000, divisions: 49, label: controller.money(limit), onChanged: (v) => controller.setBudget(category, v)),
            ])));
          }),
      ]),
    );
  }

  void _addBudget(BuildContext context) {
    const categories = ['Food', 'Transport', 'Shopping', 'Fun', 'Education', 'Health', 'Other'];
    final amount = TextEditingController();
    String category = categories.firstWhere((c) => !controller.budgets.containsKey(c), orElse: () => 'Other');
    showDialog(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, setDialogState) => AlertDialog(
      title: const Text('New monthly budget'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButtonFormField<String>(value: category, decoration: const InputDecoration(labelText: 'Category'), items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) { if (v != null) setDialogState(() => category = v); }),
        const SizedBox(height: 12),
        TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Monthly limit', prefixText: 'Rs ')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          final value = double.tryParse(amount.text.trim());
          if (value == null || value <= 0) return;
          controller.setBudget(category, value);
          Navigator.pop(dialogContext);
          amount.dispose();
        }, child: const Text('Save budget')),
      ],
    )));
  }
}
