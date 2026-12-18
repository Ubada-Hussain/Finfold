import 'package:flutter_test/flutter_test.dart';
import 'package:finfold/models/finance_transaction.dart';
import 'package:finfold/state/app_controller.dart';

void main() {
  test('personal finance state is in memory and starts empty', () async {
    final controller = AppController();
    expect(controller.transactions, isEmpty);
    expect(controller.budgets, isEmpty);
    expect(controller.subscriptions, isEmpty);

    final transaction = FinanceTransaction(
      id: 'test-1',
      type: TransactionType.expense,
      amount: 1200,
      category: 'Food',
      note: 'Lunch',
      date: DateTime.now(),
    );

    await controller.addTransaction(transaction);
    expect(controller.transactions, hasLength(1));

    await controller.updateTransaction(FinanceTransaction(
      id: 'test-1',
      type: TransactionType.expense,
      amount: 1500,
      category: 'Food',
      note: 'Dinner',
      date: DateTime.now(),
    ));
    expect(controller.transactions.single.amount, 1500);
    expect(controller.transactions.single.note, 'Dinner');

    await controller.deleteTransaction('test-1');
    expect(controller.transactions, isEmpty);
  });
}
