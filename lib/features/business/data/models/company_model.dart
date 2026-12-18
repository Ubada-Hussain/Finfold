import 'company_entry_model.dart';
import 'partner_model.dart';
import 'profit_rule_model.dart';
import 'closed_month_model.dart';

class CompanyModel {
  final String id;
  String name;
  String category; // e.g. Design Agency, Tech Startup, Cafe, E-commerce
  String currency;
  String currencySymbol;
  int partnerCount;
  List<PartnerModel> partners;
  List<ProfitRuleModel> rules;
  List<CompanyEntryModel> entries;
  List<ClosedMonthModel> closedMonths;
  DateTime createdAt;
  bool isArchived;

  CompanyModel({
    required this.id,
    required this.name,
    required this.category,
    this.currency = 'PKR',
    this.currencySymbol = 'Rs',
    required this.partnerCount,
    required this.partners,
    required this.rules,
    required this.entries,
    required this.closedMonths,
    required this.createdAt,
    this.isArchived = false,
  });

  double get currentMonthRevenue =>
      entries.where((e) => e.kind == EntryKind.revenue).fold(0.0, (s, e) => s + e.amount);

  double get currentMonthExpenses =>
      entries.where((e) => e.kind == EntryKind.expense).fold(0.0, (s, e) => s + e.amount);

  double get currentMonthCommissions =>
      entries.where((e) => e.kind == EntryKind.revenue).fold(0.0, (s, e) => s + e.commissionAmount);

  double get currentMonthNetProfit =>
      currentMonthRevenue - currentMonthCommissions - currentMonthExpenses;
}
