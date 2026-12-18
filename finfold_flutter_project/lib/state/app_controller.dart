import 'package:flutter/foundation.dart';
import '../models/finance_transaction.dart';
import '../models/subscription.dart';

/// App-wide, in-memory state. Nothing in this controller is written to disk.
/// A new AppController is created on every launch, so the app always starts clean.
class AppController extends ChangeNotifier {
  bool isLoggedIn = false;
  bool hasSeenSplash = false;
  bool isDark = false;
  bool hideAmounts = false;
  String currency = 'PKR';
  String userName = '';
  String email = '';
  int selectedTab = 0;

  final List<FinanceTransaction> transactions = [];
  final List<FinanceSubscription> subscriptions = [];
  final Map<String, double> budgets = {};

  double get incomeThisMonth => _sum(TransactionType.income);
  double get expensesThisMonth => _sum(TransactionType.expense);
  double get balance => incomeThisMonth - expensesThisMonth;

  double _sum(TransactionType type) {
    final now = DateTime.now();
    return transactions.where((t) =>
      t.type == type && t.date.year == now.year && t.date.month == now.month
    ).fold(0, (sum, t) => sum + t.amount);
  }

  double spentIn(String category) {
    final now = DateTime.now();
    return transactions.where((t) =>
      t.type == TransactionType.expense && t.category == category &&
      t.date.year == now.year && t.date.month == now.month
    ).fold(0, (sum, t) => sum + t.amount);
  }

  String money(double amount) {
    if (hideAmounts) return '••••••';
    const symbols = {'PKR': 'Rs ', 'USD': '\$ ', 'GBP': '£ ', 'AED': 'AED '};
    return '${symbols[currency] ?? '$currency '}${amount.toStringAsFixed(0)}';
  }

  Future<void> addTransaction(FinanceTransaction tx) async {
    transactions.insert(0, tx);
    notifyListeners();
  }

  Future<void> updateTransaction(FinanceTransaction tx) async {
    final index = transactions.indexWhere((item) => item.id == tx.id);
    if (index != -1) {
      transactions[index] = tx;
      transactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> setBudget(String category, double amount) async {
    if (amount <= 0) {
      budgets.remove(category);
    } else {
      budgets[category] = amount;
    }
    notifyListeners();
  }

  Future<void> addSubscription(FinanceSubscription sub) async {
    subscriptions.add(sub);
    notifyListeners();
  }

  Future<void> toggleSubscription(String id, bool active) async {
    final index = subscriptions.indexWhere((s) => s.id == id);
    if (index >= 0) {
      subscriptions[index] = subscriptions[index].copyWith(active: active);
      notifyListeners();
    }
  }

  Future<void> removeSubscription(String id) async {
    subscriptions.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  Future<void> setTab(int index) async {
    selectedTab = index;
    notifyListeners();
  }

  Future<void> setTheme(bool dark) async {
    isDark = dark;
    notifyListeners();
  }

  Future<void> setHideAmounts(bool hide) async {
    hideAmounts = hide;
    notifyListeners();
  }

  Future<void> setCurrency(String value) async {
    currency = value;
    notifyListeners();
  }

  Future<void> login(String name, String userEmail) async {
    userName = name.trim();
    email = userEmail.trim();
    isLoggedIn = true;
    hasSeenSplash = true;
    notifyListeners();
  }

  Future<void> updateProfile(String name, String userEmail) async {
    userName = name.trim();
    email = userEmail.trim();
    notifyListeners();
  }

  Future<void> logout() async {
    isLoggedIn = false;
    notifyListeners();
  }

  Future<void> markSplashSeen() async {
    hasSeenSplash = true;
    notifyListeners();
  }

  /// Clears personal finance data in the current session. No sample data is seeded.
  Future<void> resetData() async {
    transactions.clear();
    subscriptions.clear();
    budgets.clear();
    notifyListeners();
  }
}
