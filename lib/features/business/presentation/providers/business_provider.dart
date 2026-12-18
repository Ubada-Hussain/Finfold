import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/company_entry_model.dart';
import '../../data/models/company_model.dart';
import '../../data/models/partner_model.dart';
import '../../data/models/profit_rule_model.dart';
import '../../data/models/closed_month_model.dart';

class RuleDeductionResult {
  final ProfitRuleModel rule;
  final double amount;
  RuleDeductionResult({required this.rule, required this.amount});
}

class PartnerShareResult {
  final PartnerModel partner;
  final double amount;
  PartnerShareResult({required this.partner, required this.amount});
}

class MonthCalculationResult {
  final double revenue;
  final double commission;
  final double expense;
  final double netProfit;
  final List<RuleDeductionResult> deductions;
  final double pool;
  final List<PartnerShareResult> partnerShares;

  MonthCalculationResult({
    required this.revenue,
    required this.commission,
    required this.expense,
    required this.netProfit,
    required this.deductions,
    required this.pool,
    required this.partnerShares,
  });
}

class BusinessProvider extends ChangeNotifier {
  String _activeCompanyId = 'c1';
  final String _currentMonthKey = '2026-10';
  String _selectedMonthKey = '2026-10';

  // MULTI-BUSINESS REPOSITORY
  final List<CompanyModel> _companies = [
    // 1. Punchy Studio
    CompanyModel(
      id: 'c1',
      name: 'Punchy Studio',
      category: 'Design & Branding Agency',
      currency: 'PKR',
      currencySymbol: 'Rs',
      partnerCount: 2,
      createdAt: DateTime(2026, 1, 15),
      partners: [
        PartnerModel(id: 'p1', name: 'You', sharePct: 50.0, isMe: true),
        PartnerModel(id: 'p2', name: 'Hamza', sharePct: 50.0, isMe: false),
      ],
      rules: [
        ProfitRuleModel(id: 'r1', name: 'Tax Reserve', ruleType: RuleType.pctNet, value: 10.0),
        ProfitRuleModel(id: 'r2', name: 'Emergency Fund', ruleType: RuleType.pctRemaining, value: 15.0),
        ProfitRuleModel(id: 'r3', name: 'Office Buffer', ruleType: RuleType.fixed, value: 5000.0),
      ],
      entries: [
        CompanyEntryModel(
          id: 'e1',
          label: 'Brand Identity Project',
          amount: 250000.0,
          kind: EntryKind.revenue,
          category: 'Client Work',
          date: DateTime(2026, 10, 5),
          referrerName: 'Saad Ali',
          commissionPct: 10.0,
        ),
        CompanyEntryModel(
          id: 'e2',
          label: 'Website Redesign Retainer',
          amount: 120000.0,
          kind: EntryKind.revenue,
          category: 'Retainer',
          date: DateTime(2026, 10, 12),
        ),
        CompanyEntryModel(
          id: 'e3',
          label: 'Studio Office Rent',
          amount: 45000.0,
          kind: EntryKind.expense,
          category: 'Rent',
          date: DateTime(2026, 10, 2),
        ),
        CompanyEntryModel(
          id: 'e4',
          label: 'Cloud & Hosting (AWS)',
          amount: 14500.0,
          kind: EntryKind.expense,
          category: 'Software',
          date: DateTime(2026, 10, 8),
        ),
        CompanyEntryModel(
          id: 'e5',
          label: 'Freelance Copywriter',
          amount: 22000.0,
          kind: EntryKind.expense,
          category: 'Contractors',
          date: DateTime(2026, 10, 18),
        ),
      ],
      closedMonths: [
        ClosedMonthModel(
          monthKey: '2026-09',
          label: 'Sep 2026',
          lockedOn: '01 Oct 2026',
          revenue: 310000.0,
          commission: 15000.0,
          expense: 65000.0,
          netProfit: 230000.0,
          pool: 172000.0,
          payouts: [
            PartnerPayout(partnerId: 'p1', partnerName: 'You', sharePct: 50.0, amount: 86000.0, isPaid: true, isWithdrawn: true),
            PartnerPayout(partnerId: 'p2', partnerName: 'Hamza', sharePct: 50.0, amount: 86000.0, isPaid: true),
          ],
        ),
      ],
    ),

    // 2. Apex Technologies
    CompanyModel(
      id: 'c2',
      name: 'Apex Technologies',
      category: 'Software & Mobile Apps',
      currency: 'USD',
      currencySymbol: '\$',
      partnerCount: 3,
      createdAt: DateTime(2026, 3, 1),
      partners: [
        PartnerModel(id: 'ap1', name: 'You', sharePct: 40.0, isMe: true),
        PartnerModel(id: 'ap2', name: 'Tariq', sharePct: 30.0, isMe: false),
        PartnerModel(id: 'ap3', name: 'Bilal', sharePct: 30.0, isMe: false),
      ],
      rules: [
        ProfitRuleModel(id: 'ar1', name: 'Server & R&D Reserve', ruleType: RuleType.pctNet, value: 12.0),
        ProfitRuleModel(id: 'ar2', name: 'Company Sinking Fund', ruleType: RuleType.fixed, value: 2000.0),
      ],
      entries: [
        CompanyEntryModel(
          id: 'ae1',
          label: 'Fintech SaaS Development Milestone',
          amount: 32000.0,
          kind: EntryKind.revenue,
          category: 'Client Development',
          date: DateTime(2026, 10, 4),
          referrerName: 'John Mark',
          commissionPct: 5.0,
        ),
        CompanyEntryModel(
          id: 'ae2',
          label: 'Cloud Infrastructure (GCP)',
          amount: 4200.0,
          kind: EntryKind.expense,
          category: 'Infrastructure',
          date: DateTime(2026, 10, 10),
        ),
        CompanyEntryModel(
          id: 'ae3',
          label: 'Contract UI/UX Designer',
          amount: 3500.0,
          kind: EntryKind.expense,
          category: 'Contractors',
          date: DateTime(2026, 10, 15),
        ),
      ],
      closedMonths: [],
    ),

    // 3. Urban Roast Cafe
    CompanyModel(
      id: 'c3',
      name: 'Urban Roast Cafe',
      category: 'F&B / Hospitality',
      currency: 'PKR',
      currencySymbol: 'Rs',
      partnerCount: 2,
      createdAt: DateTime(2026, 5, 20),
      partners: [
        PartnerModel(id: 'up1', name: 'You', sharePct: 60.0, isMe: true),
        PartnerModel(id: 'up2', name: 'Zubair', sharePct: 40.0, isMe: false),
      ],
      rules: [
        ProfitRuleModel(id: 'ur1', name: 'Equipment Maintenance Reserve', ruleType: RuleType.fixed, value: 15000.0),
        ProfitRuleModel(id: 'ur2', name: 'Inventory Buffer', ruleType: RuleType.pctRemaining, value: 10.0),
      ],
      entries: [
        CompanyEntryModel(
          id: 'ue1',
          label: 'October Retail Coffee & Food Sales',
          amount: 480000.0,
          kind: EntryKind.revenue,
          category: 'Retail Sales',
          date: DateTime(2026, 10, 15),
        ),
        CompanyEntryModel(
          id: 'ue2',
          label: 'Specialty Coffee Beans Inventory',
          amount: 110000.0,
          kind: EntryKind.expense,
          category: 'Inventory',
          date: DateTime(2026, 10, 3),
        ),
        CompanyEntryModel(
          id: 'ue3',
          label: 'Cafe Space Commercial Lease',
          amount: 85000.0,
          kind: EntryKind.expense,
          category: 'Rent',
          date: DateTime(2026, 10, 1),
        ),
        CompanyEntryModel(
          id: 'ue4',
          label: 'Barista & Staff Payroll',
          amount: 90000.0,
          kind: EntryKind.expense,
          category: 'Staff Payroll',
          date: DateTime(2026, 10, 20),
        ),
      ],
      closedMonths: [],
    ),
  ];

  // ==========================================
  // SUPER ADMIN MULTI-COMPANY OPERATIONS
  // ==========================================
  List<CompanyModel> get allCompanies => _companies.where((c) => !c.isArchived).toList();

  String get activeCompanyId => _activeCompanyId;

  CompanyModel get activeCompany {
    final idx = _companies.indexWhere((c) => c.id == _activeCompanyId);
    return idx != -1 ? _companies[idx] : _companies.first;
  }

  void switchActiveCompany(String companyId) {
    if (_companies.any((c) => c.id == companyId)) {
      _activeCompanyId = companyId;
      _selectedMonthKey = _currentMonthKey;
      notifyListeners();
    }
  }

  void registerNewCompany({
    required String name,
    required String category,
    required int partnerCount,
    required String currency,
  }) {
    final symbol = currency == 'USD' ? '\$' : (currency == 'GBP' ? '£' : (currency == 'AED' ? 'AED' : 'Rs'));
    final count = partnerCount.clamp(1, 5);

    final newPartners = <PartnerModel>[
      PartnerModel(id: 'p1_${const Uuid().v4().substring(0, 4)}', name: 'You', sharePct: (100 / count), isMe: true),
    ];
    for (int i = 2; i <= count; i++) {
      newPartners.add(
        PartnerModel(id: 'p${i}_${const Uuid().v4().substring(0, 4)}', name: 'Partner $i', sharePct: (100 / count)),
      );
    }

    final newComp = CompanyModel(
      id: const Uuid().v4(),
      name: name.trim().isEmpty ? 'New Company' : name.trim(),
      category: category.trim().isEmpty ? 'General Business' : category.trim(),
      currency: currency,
      currencySymbol: symbol,
      partnerCount: count,
      partners: newPartners,
      rules: [
        ProfitRuleModel(id: const Uuid().v4(), name: 'Tax Reserve', ruleType: RuleType.pctNet, value: 10.0),
      ],
      entries: [],
      closedMonths: [],
      createdAt: DateTime.now(),
    );

    _companies.add(newComp);
    _activeCompanyId = newComp.id;
    _selectedMonthKey = _currentMonthKey;
    notifyListeners();
  }

  void updateCompanyDetails(String companyId, {String? name, String? category, String? currency}) {
    final idx = _companies.indexWhere((c) => c.id == companyId);
    if (idx != -1) {
      if (name != null && name.trim().isNotEmpty) _companies[idx].name = name.trim();
      if (category != null && category.trim().isNotEmpty) _companies[idx].category = category.trim();
      if (currency != null) {
        _companies[idx].currency = currency;
        _companies[idx].currencySymbol =
            currency == 'USD' ? '\$' : (currency == 'GBP' ? '£' : (currency == 'AED' ? 'AED' : 'Rs'));
      }
      notifyListeners();
    }
  }

  void deleteCompany(String companyId) {
    if (_companies.where((c) => !c.isArchived).length <= 1) return;
    final idx = _companies.indexWhere((c) => c.id == companyId);
    if (idx != -1) {
      _companies[idx].isArchived = true;
      if (_activeCompanyId == companyId) {
        _activeCompanyId = allCompanies.first.id;
      }
      notifyListeners();
    }
  }

  // Platform Global Overview Metrics
  int get totalPlatformCompaniesCount => allCompanies.length;

  double get totalPlatformMonthlyRevenue =>
      allCompanies.fold(0.0, (s, c) => s + c.currentMonthRevenue);

  double get totalPlatformMonthlyNetProfit =>
      allCompanies.fold(0.0, (s, c) => s + c.currentMonthNetProfit);

  int get totalPlatformPartnersCount =>
      allCompanies.fold(0, (s, c) => s + c.partnerCount);

  // ==========================================
  // ACTIVE COMPANY PROXY GETTERS & METHODS
  // ==========================================
  String get companyName => activeCompany.name;
  int get partnerCount => activeCompany.partnerCount;
  String get currency => activeCompany.currency;
  String get currencySymbol => activeCompany.currencySymbol;
  String get currentMonthKey => _currentMonthKey;
  String get selectedMonthKey => _selectedMonthKey;
  List<PartnerModel> get partners => activeCompany.partners;
  List<ProfitRuleModel> get rules => activeCompany.rules;
  List<CompanyEntryModel> get entries => activeCompany.entries;
  List<ClosedMonthModel> get closedMonths => activeCompany.closedMonths;

  bool get isSelectedMonthClosed => activeCompany.closedMonths.any((c) => c.monthKey == _selectedMonthKey);
  ClosedMonthModel? get currentClosedSnapshot {
    final idx = activeCompany.closedMonths.indexWhere((c) => c.monthKey == _selectedMonthKey);
    return idx != -1 ? activeCompany.closedMonths[idx] : null;
  }

  bool get hasCurrentMonthData => activeCompany.entries.isNotEmpty;

  List<String> get availableMonthKeys {
    final keys = <String>{_currentMonthKey};
    for (var c in activeCompany.closedMonths) {
      keys.add(c.monthKey);
    }
    return keys.toList()..sort((a, b) => b.compareTo(a));
  }

  void setupCompany({
    required String name,
    required int count,
    required String currency,
  }) {
    activeCompany.name = name.trim().isEmpty ? 'Company' : name.trim();
    activeCompany.partnerCount = count.clamp(1, 5);
    activeCompany.currency = currency;
    activeCompany.currencySymbol =
        currency == 'USD' ? '\$' : (currency == 'GBP' ? '£' : (currency == 'AED' ? 'AED' : 'Rs'));

    if (activeCompany.partners.length != activeCompany.partnerCount) {
      final newPartners = <PartnerModel>[
        PartnerModel(id: 'p1', name: 'You', sharePct: (100 / activeCompany.partnerCount), isMe: true),
      ];
      for (int i = 2; i <= activeCompany.partnerCount; i++) {
        newPartners.add(
          PartnerModel(id: 'p$i', name: 'Partner $i', sharePct: (100 / activeCompany.partnerCount)),
        );
      }
      activeCompany.partners = newPartners;
    }
    notifyListeners();
  }

  void setSelectedMonth(String monthKey) {
    _selectedMonthKey = monthKey;
    notifyListeners();
  }

  MonthCalculationResult get currentCalculation {
    if (isSelectedMonthClosed) {
      final closed = activeCompany.closedMonths.firstWhere((c) => c.monthKey == _selectedMonthKey);
      return MonthCalculationResult(
        revenue: closed.revenue,
        commission: closed.commission,
        expense: closed.expense,
        netProfit: closed.netProfit,
        deductions: [],
        pool: closed.pool,
        partnerShares: closed.payouts.map((p) => PartnerShareResult(
          partner: PartnerModel(id: p.partnerId, name: p.partnerName, sharePct: p.sharePct, isMe: p.partnerId == 'p1'),
          amount: p.amount,
        )).toList(),
      );
    }

    double rev = 0;
    double comm = 0;
    double exp = 0;

    for (var e in activeCompany.entries) {
      if (e.kind == EntryKind.revenue) {
        rev += e.amount;
        comm += e.commissionAmount;
      } else {
        exp += e.amount;
      }
    }

    final net = rev - comm - exp;
    double remaining = net > 0 ? net : 0;
    final List<RuleDeductionResult> deductions = [];

    for (var r in activeCompany.rules) {
      double deductionAmt = 0;
      if (net > 0) {
        if (r.ruleType == RuleType.pctNet) {
          deductionAmt = (net * r.value / 100);
        } else if (r.ruleType == RuleType.pctRemaining) {
          deductionAmt = (remaining * r.value / 100);
        } else {
          deductionAmt = r.value;
        }

        if (deductionAmt > remaining) deductionAmt = remaining;
        if (deductionAmt < 0) deductionAmt = 0;
        remaining -= deductionAmt;
      }
      deductions.add(RuleDeductionResult(rule: r, amount: deductionAmt));
    }

    final pool = net > 0 ? remaining : 0.0;

    final List<PartnerShareResult> shares = activeCompany.partners.map((p) {
      final shareAmt = pool * (p.sharePct / 100.0);
      return PartnerShareResult(partner: p, amount: shareAmt);
    }).toList();

    return MonthCalculationResult(
      revenue: rev,
      commission: comm,
      expense: exp,
      netProfit: net,
      deductions: deductions,
      pool: pool,
      partnerShares: shares,
    );
  }

  void addEntry(CompanyEntryModel entry) {
    activeCompany.entries.insert(0, entry);
    notifyListeners();
  }

  void deleteEntry(String id) {
    if (isSelectedMonthClosed) return;
    activeCompany.entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void updatePartner(String partnerId, {String? name, double? sharePct}) {
    final idx = activeCompany.partners.indexWhere((p) => p.id == partnerId);
    if (idx != -1) {
      if (name != null) activeCompany.partners[idx].name = name;
      if (sharePct != null) activeCompany.partners[idx].sharePct = sharePct.clamp(0, 100);
      notifyListeners();
    }
  }

  double get totalPartnerShare => activeCompany.partners.fold(0.0, (sum, p) => sum + p.sharePct);

  void addPartner(String name) {
    if (activeCompany.partners.length >= 5) return;
    final id = 'p${activeCompany.partners.length + 1}';
    activeCompany.partners.add(
      PartnerModel(id: id, name: name.trim().isEmpty ? 'Partner ${activeCompany.partners.length + 1}' : name.trim(), sharePct: 0),
    );
    activeCompany.partnerCount = activeCompany.partners.length;
    balancePartnerShares100();
  }

  void removePartner(String partnerId) {
    if (activeCompany.partners.length <= 1) return;
    final p = activeCompany.partners.firstWhere((element) => element.id == partnerId);
    if (p.isMe) return;
    activeCompany.partners.removeWhere((element) => element.id == partnerId);
    activeCompany.partnerCount = activeCompany.partners.length;
    balancePartnerShares100();
  }

  void balancePartnerShares100() {
    if (activeCompany.partners.isEmpty) return;
    final equalShare = double.parse((100.0 / activeCompany.partners.length).toStringAsFixed(1));
    for (var p in activeCompany.partners) {
      p.sharePct = equalShare;
    }
    final delta = 100.0 - (activeCompany.partners.fold(0.0, (s, p) => s + p.sharePct));
    activeCompany.partners.first.sharePct += delta;
    notifyListeners();
  }

  void normalizePartnersTo100() {
    final total = totalPartnerShare;
    if (total == 0) {
      balancePartnerShares100();
      return;
    }
    for (var p in activeCompany.partners) {
      p.sharePct = double.parse((p.sharePct / total * 100).toStringAsFixed(1));
    }
    final delta = 100.0 - (activeCompany.partners.fold(0.0, (s, p) => s + p.sharePct));
    activeCompany.partners.first.sharePct += delta;
    notifyListeners();
  }

  void addRule(ProfitRuleModel rule) {
    if (activeCompany.rules.length >= 6) return;
    activeCompany.rules.add(rule);
    notifyListeners();
  }

  void updateRule(String ruleId, {String? name, RuleType? ruleType, double? value}) {
    final idx = activeCompany.rules.indexWhere((r) => r.id == ruleId);
    if (idx != -1) {
      if (name != null) activeCompany.rules[idx].name = name;
      if (ruleType != null) activeCompany.rules[idx].ruleType = ruleType;
      if (value != null) activeCompany.rules[idx].value = value.clamp(0, 10000000);
      notifyListeners();
    }
  }

  void removeRule(String ruleId) {
    activeCompany.rules.removeWhere((r) => r.id == ruleId);
    notifyListeners();
  }

  void moveRule(int index, int direction) {
    final newIndex = index + direction;
    if (newIndex < 0 || newIndex >= activeCompany.rules.length) return;
    final item = activeCompany.rules.removeAt(index);
    activeCompany.rules.insert(newIndex, item);
    notifyListeners();
  }

  bool closeCurrentMonth() {
    if (!hasCurrentMonthData || totalPartnerShare != 100.0) return false;

    final calc = currentCalculation;
    final now = DateTime.now();
    final dayStr = now.day.toString().padLeft(2, '0');
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final monthName = months[now.month - 1];
    final lockedOnStr = '$dayStr $monthName ${now.year}';

    final payouts = calc.partnerShares.map((s) => PartnerPayout(
      partnerId: s.partner.id,
      partnerName: s.partner.name,
      sharePct: s.partner.sharePct,
      amount: s.amount,
      isPaid: false,
      isWithdrawn: false,
    )).toList();

    final closed = ClosedMonthModel(
      monthKey: _currentMonthKey,
      label: 'Oct 2026',
      lockedOn: lockedOnStr,
      revenue: calc.revenue,
      commission: calc.commission,
      expense: calc.expense,
      netProfit: calc.netProfit,
      pool: calc.pool,
      payouts: payouts,
    );

    activeCompany.closedMonths.insert(0, closed);
    _selectedMonthKey = _currentMonthKey;
    notifyListeners();
    return true;
  }

  void markPayoutPaid(String monthKey, String partnerId) {
    final mIdx = activeCompany.closedMonths.indexWhere((c) => c.monthKey == monthKey);
    if (mIdx != -1) {
      final pIdx = activeCompany.closedMonths[mIdx].payouts.indexWhere((p) => p.partnerId == partnerId);
      if (pIdx != -1) {
        activeCompany.closedMonths[mIdx].payouts[pIdx].isPaid = true;
        notifyListeners();
      }
    }
  }

  void withdrawPartnerShare(String monthKey, String partnerId) {
    final mIdx = activeCompany.closedMonths.indexWhere((c) => c.monthKey == monthKey);
    if (mIdx != -1) {
      final pIdx = activeCompany.closedMonths[mIdx].payouts.indexWhere((p) => p.partnerId == partnerId);
      if (pIdx != -1) {
        activeCompany.closedMonths[mIdx].payouts[pIdx].isWithdrawn = true;
        activeCompany.closedMonths[mIdx].payouts[pIdx].isPaid = true;
        notifyListeners();
      }
    }
  }
}
