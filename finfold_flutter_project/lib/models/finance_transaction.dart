enum TransactionType { income, expense }

class FinanceTransaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String category;
  final String note;
  final DateTime date;

  const FinanceTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
  });
}
