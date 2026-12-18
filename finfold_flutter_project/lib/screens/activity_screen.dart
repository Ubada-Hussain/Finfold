import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import '../models/finance_transaction.dart';
import 'add_transaction_screen.dart';

class ActivityScreen extends StatelessWidget {
  final AppController controller;
  const ActivityScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final items = [...controller.transactions]..sort((a,b) => b.date.compareTo(a.date));
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('Activity', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      const Text('A clear record of money coming in and going out.'),
      const SizedBox(height: 18),
      if (items.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(30), child: Text('No transactions yet.')))
      else ...items.map((tx) => Card(
        child: ListTile(
          onTap: () => _showDetails(context, tx),
          leading: CircleAvatar(child: Icon(tx.type == TransactionType.income ? Icons.south_west : Icons.north_east)),
          title: Text(tx.note, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('${tx.category} · ${tx.date.day}/${tx.date.month}/${tx.date.year}'),
          trailing: Text('${tx.type == TransactionType.income ? '+' : '−'}${controller.money(tx.amount)}',
            style: TextStyle(fontWeight: FontWeight.bold, color: tx.type == TransactionType.income ? Colors.green : null)),
        ),
      )),
    ]);
  }

  void _showDetails(BuildContext context, FinanceTransaction tx) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (sheetContext) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Transaction details', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          Center(child: Text(controller.money(tx.amount), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900))),
          Center(child: Chip(label: Text(tx.type.name.toUpperCase()))),
          const Divider(height: 28),
          _detailRow(context, 'Description', tx.note),
          _detailRow(context, 'Category', tx.category),
          _detailRow(context, 'Date', '${tx.date.day}/${tx.date.month}/${tx.date.year}'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(sheetContext);
                Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(controller: controller, transaction: tx)));
              },
              icon: const Icon(Icons.edit_outlined), label: const Text('Edit'),
            )),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(
              onPressed: () async {
                await controller.deleteTransaction(tx.id);
                if (sheetContext.mounted) Navigator.pop(sheetContext);
              },
              icon: const Icon(Icons.delete_outline), label: const Text('Delete'),
            )),
          ]),
        ]),
      )),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))]),
  );
}
