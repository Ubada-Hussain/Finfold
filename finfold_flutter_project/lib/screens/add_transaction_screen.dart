import 'package:flutter/material.dart';
import '../models/finance_transaction.dart';
import '../state/app_controller.dart';

class AddTransactionScreen extends StatefulWidget {
  final AppController controller;
  final FinanceTransaction? transaction;
  const AddTransactionScreen({super.key, required this.controller, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _key = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  TransactionType type = TransactionType.expense;
  String category = 'Food';
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    if (tx != null) {
      type = tx.type;
      _amount.text = tx.amount.toString();
      _note.text = tx.note;
      category = tx.category;
      date = tx.date;
    }
  }

  List<String> get categories => type == TransactionType.income
      ? ['Allowance', 'Freelance', 'Salary', 'Gift', 'Other']
      : ['Food', 'Transport', 'Shopping', 'Fun', 'Education', 'Subscriptions', 'Other'];

  @override
  void dispose() { _amount.dispose(); _note.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.transaction == null ? 'Add transaction' : 'Edit transaction')),
    body: Form(key: _key, child: ListView(padding: const EdgeInsets.all(20), children: [
      SegmentedButton<TransactionType>(
        segments: const [
          ButtonSegment(value: TransactionType.expense, label: Text('Expense'), icon: Icon(Icons.north_east)),
          ButtonSegment(value: TransactionType.income, label: Text('Income'), icon: Icon(Icons.south_west)),
        ],
        selected: {type},
        onSelectionChanged: (v) => setState(() { type = v.first; category = categories.first; }),
      ),
      const SizedBox(height: 18),
      Text('Amount', style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      TextFormField(
        controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        decoration: InputDecoration(prefixText: '${widget.controller.currency}  ', hintText: '0.00'),
        validator: (v) { final n = double.tryParse(v ?? ''); return n == null || n <= 0 ? 'Enter an amount greater than zero' : null; },
      ),
      const SizedBox(height: 18),
      TextFormField(controller: _note, decoration: const InputDecoration(labelText: 'What was it for?', prefixIcon: Icon(Icons.edit_note)), validator: (v) => v == null || v.trim().isEmpty ? 'Add a short description' : null),
      const SizedBox(height: 18),
      DropdownButtonFormField<String>(
        value: category, decoration: const InputDecoration(labelText: 'Category'),
        items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (v) => setState(() => category = v!),
      ),
      const SizedBox(height: 18),
      Card(child: ListTile(
        leading: const Icon(Icons.calendar_month),
        title: const Text('Transaction date'),
        subtitle: Text('${date.day}/${date.month}/${date.year}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final selected = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime(2100));
          if (selected != null) setState(() => date = selected);
        },
      )),
      const SizedBox(height: 24),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        onPressed: () async {
          if (!_key.currentState!.validate()) return;
          final existing = widget.transaction;
          final updated = FinanceTransaction(
            id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
            type: type, amount: double.parse(_amount.text), category: category,
            note: _note.text.trim(), date: date,
          );
          if (existing == null) {
            await widget.controller.addTransaction(updated);
          } else {
            await widget.controller.updateTransaction(updated);
          }
          if (context.mounted) Navigator.pop(context);
        },
        child: Text(widget.transaction == null ? 'Save transaction' : 'Update transaction'),
      ),
    ])),
  );
}
