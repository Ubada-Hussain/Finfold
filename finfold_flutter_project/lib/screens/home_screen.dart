import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import '../models/finance_transaction.dart';
import '../widgets/finance_ring.dart';
import '../widgets/section_title.dart';
import 'activity_screen.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppController controller;
  const HomeScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final recent = controller.transactions.take(4).toList();
    final total = controller.incomeThisMonth + controller.expensesThisMonth;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Good ${DateTime.now().hour < 12 ? 'morning' : 'afternoon'}, ${controller.userName}', style: Theme.of(context).textTheme.bodyMedium),
            Text('Your money, in focus.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
          ])),
          CircleAvatar(child: Text(controller.userName.isEmpty ? 'A' : controller.userName[0].toUpperCase())),
        ]),
        const SizedBox(height: 20),
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('TOTAL BALANCE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11)),
          const SizedBox(height: 6),
          Text(controller.money(controller.balance), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _moneyStat(context, 'Income', controller.money(controller.incomeThisMonth), Icons.arrow_downward, Colors.green)),
            Expanded(child: _moneyStat(context, 'Expenses', controller.money(controller.expensesThisMonth), Icons.arrow_upward, Colors.deepOrange)),
          ]),
        ]))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
          const SectionTitle('Monthly snapshot'),
          const SizedBox(height: 12),
          Row(children: [
            FinanceRing(income: controller.incomeThisMonth, expenses: controller.expensesThisMonth, centerText: total == 0 ? '—' : '${(controller.expensesThisMonth / total * 100).round()}%'),
            const SizedBox(width: 18),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _legend(context, Colors.orange, 'Income', controller.money(controller.incomeThisMonth)),
              const SizedBox(height: 14),
              _legend(context, Colors.green, 'Expenses', controller.money(controller.expensesThisMonth)),
            ])),
          ]),
        ]))),
        const SizedBox(height: 16),
        Card(color: Theme.of(context).colorScheme.primaryContainer, child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('YOUR FINANCE STORY', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text(controller.expensesThisMonth <= controller.incomeThisMonth
              ? 'You are spending within your income this month. Keep building that breathing room.'
              : 'Your spending is higher than your income this month. Review your categories and adjust your plan.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('You have ${controller.transactions.length} transactions recorded.', style: Theme.of(context).textTheme.bodySmall),
        ]))),
        const SizedBox(height: 18),
        SectionTitle('Recent activity', action: 'See all', onAction: () => controller.setTab(1)),
        if (recent.isEmpty) const Text('No transactions yet. Add your first one.')
        else ...recent.map((tx) => _transactionTile(context, tx)),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(controller: controller))),
          icon: const Icon(Icons.add), label: const Text('Add transaction'),
        ),
      ],
    );
  }

  Widget _moneyStat(BuildContext context, String label, String value, IconData icon, Color color) => Row(children: [
    CircleAvatar(radius: 17, backgroundColor: color.withOpacity(.12), child: Icon(icon, size: 17, color: color)),
    const SizedBox(width: 8),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
    ])),
  ]);

  Widget _legend(BuildContext context, Color color, String label, String value) => Row(children: [
    Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 7),
    Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
    Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
  ]);

  Widget _transactionTile(BuildContext context, FinanceTransaction tx) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(child: Icon(tx.type == TransactionType.income ? Icons.south_west : Icons.north_east)),
    title: Text(tx.note, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text('${tx.category} · ${tx.date.day}/${tx.date.month}/${tx.date.year}'),
    trailing: Text('${tx.type == TransactionType.income ? '+' : '−'}${controller.money(tx.amount)}', style: TextStyle(fontWeight: FontWeight.bold, color: tx.type == TransactionType.income ? Colors.green : null)),
  );
}
