class FinanceSubscription {
  final String id;
  final String name;
  final double amount;
  final String cycle;
  final DateTime nextPayment;
  final bool active;

  const FinanceSubscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.nextPayment,
    this.active = true,
  });

  FinanceSubscription copyWith({bool? active}) => FinanceSubscription(
    id: id,
    name: name,
    amount: amount,
    cycle: cycle,
    nextPayment: nextPayment,
    active: active ?? this.active,
  );
}
