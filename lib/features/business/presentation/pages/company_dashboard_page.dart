import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/models/company_entry_model.dart';
import '../providers/business_provider.dart';
import 'company_setup_page.dart';
import 'company_ledger_page.dart';
import 'profit_rules_page.dart';
import 'partners_share_page.dart';
import 'close_month_page.dart';
import 'business_admin_page.dart';

class CompanyDashboardPage extends StatelessWidget {
  const CompanyDashboardPage({super.key});

  void _showAddModal(BuildContext context, EntryKind kind) {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final referrerCtrl = TextEditingController();
    final commissionCtrl = TextEditingController(text: '10');
    bool hasReferrer = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kind == EntryKind.revenue ? 'Add revenue' : 'Add company expense',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: kind == EntryKind.revenue ? 'Client / Project Name' : 'Expense / Vendor Name',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount (PKR)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (kind == EntryKind.revenue) ...[
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Referred by someone?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Deduct client finder / referral commission', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    value: hasReferrer,
                    activeThumbColor: AppColors.brandOrange,
                    onChanged: (val) => setModalState(() => hasReferrer = val),
                  ),
                  if (hasReferrer) ...[
                    TextField(
                      controller: referrerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Referrer Name (e.g. Saad Ali)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: commissionCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Commission %',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      final amt = double.tryParse(amountCtrl.text.trim());
                      if (title.isNotEmpty && amt != null && amt > 0) {
                        final commPct = hasReferrer ? double.tryParse(commissionCtrl.text.trim()) : null;
                        Provider.of<BusinessProvider>(context, listen: false).addEntry(
                          CompanyEntryModel(
                            id: const Uuid().v4(),
                            label: title,
                            amount: amt,
                            kind: kind,
                            category: kind == EntryKind.revenue ? 'Client Work' : 'General Expense',
                            date: DateTime.now(),
                            referrerName: hasReferrer ? referrerCtrl.text.trim() : null,
                            commissionPct: commPct,
                          ),
                        );
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text('Save', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BusinessProvider>(context);
    final calc = provider.currentCalculation;
    final symbol = provider.currencySymbol;
    final isClosed = provider.isSelectedMonthClosed;
    final closedSnap = provider.currentClosedSnapshot;

    final String monthLabel = isClosed ? (closedSnap?.label ?? 'Closed') : 'October 2026';
    final double maxRev = calc.revenue > 0 ? calc.revenue : 1.0;

    // Build multi-colored stacked segments
    final List<Widget> stackSegments = [];
    final List<Map<String, dynamic>> profitLines = [];

    if (calc.netProfit > 0) {
      int colorIdx = 0;
      for (var d in calc.deductions) {
        final color = AppColors.palette[colorIdx % AppColors.palette.length];
        colorIdx++;
        final flexVal = (d.amount / calc.netProfit * 100).clamp(1, 100).toInt();
        stackSegments.add(
          Expanded(
            flex: flexVal,
            child: Container(color: color),
          ),
        );
        profitLines.add({
          'name': d.rule.name,
          'sub': d.rule.ruleDescription,
          'amount': CurrencyFormatter.format(d.amount, symbol: symbol),
          'color': color,
        });
      }

      // Left to share
      final poolColor = AppColors.palette[colorIdx % AppColors.palette.length];
      profitLines.add({
        'name': 'Left to share',
        'sub': 'Divided between partners',
        'amount': CurrencyFormatter.format(calc.pool, symbol: symbol),
        'color': poolColor,
      });

      // Partner shares in stacked bar
      for (int i = 0; i < calc.partnerShares.length; i++) {
        final share = calc.partnerShares[i];
        final pColor = AppColors.palette[(colorIdx + 1 + i) % AppColors.palette.length];
        final flexVal = (share.amount / calc.netProfit * 100).clamp(1, 100).toInt();
        stackSegments.add(
          Expanded(
            flex: flexVal,
            child: Container(color: pColor),
          ),
        );
        profitLines.add({
          'name': share.partner.name + (share.partner.isMe ? ' (You)' : ''),
          'sub': '${share.partner.sharePct.toInt()}% share',
          'amount': CurrencyFormatter.format(share.amount, symbol: symbol),
          'color': pColor,
        });
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Company books',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
            Text(
              provider.companyName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Admin Control Center',
            icon: const Icon(Icons.admin_panel_settings_outlined, color: AppColors.textPrimary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BusinessAdminPage()),
              );
            },
          ),
          IconButton(
            tooltip: 'Profit rules',
            icon: const Icon(Icons.tune_rounded, color: AppColors.textPrimary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfitRulesPage()),
              );
            },
          ),
          IconButton(
            tooltip: 'Company setup',
            icon: const Icon(Icons.settings_outlined, color: AppColors.textPrimary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CompanySetupPage()),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Chips (horizontal scroll)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: provider.availableMonthKeys.map((mKey) {
                  final isSelected = provider.selectedMonthKey == mKey;
                  final isKeyClosed = provider.closedMonths.any((c) => c.monthKey == mKey);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isKeyClosed) ...[
                            const Icon(Icons.lock_rounded, size: 12, color: Colors.orange),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            mKey == provider.currentMonthKey ? 'Oct 2026' : 'Sep 2026',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      showCheckmark: false,
                      onSelected: (_) => provider.setSelectedMonth(mKey),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Locked banner pill if applicable
            if (isClosed)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.revenueGreenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded, size: 16, color: AppColors.revenueGreen),
                    const SizedBox(width: 8),
                    Text(
                      'Locked on ${closedSnap?.lockedOn ?? "recently"}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.revenueGreen),
                    ),
                  ],
                ),
              ),

            // HERO CARD (Deep Rich Dark Brown with Multi-Color Stacked Bar)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.hero,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Net profit',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.heroText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.format(calc.netProfit, symbol: symbol),
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: AppColors.heroText,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (calc.netProfit > 0) ...[
                    // Multi-color Stacked Bar
                    Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        children: stackSegments,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'How this month\'s profit is shared out',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.heroText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'No profit to share this month. Nothing is allocated.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.heroText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // CARD 1: "From revenue to profit" with Proportional Horizontal Bars
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FROM REVENUE TO PROFIT',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildFlowRow('Revenue', calc.revenue, maxRev, symbol, AppColors.revenueGreen, isPositive: true),
                  _buildFlowRow('Referral commissions', calc.commission, maxRev, symbol, AppColors.warnAmber, isNegative: true),
                  _buildFlowRow('Expenses', calc.expense, maxRev, symbol, AppColors.expenseRed, isNegative: true),
                  _buildFlowRow('Net profit', calc.netProfit > 0 ? calc.netProfit : 0, maxRev, symbol, AppColors.revenueGreen, isNet: true),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // CARD 2: "Where the profit goes" (Colored Dots + Rule & Partner Breakdown)
            if (calc.netProfit > 0)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WHERE THE PROFIT GOES',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 14),

                    ...profitLines.map((line) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: line['color'] as Color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line['name'] as String,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                ),
                                Text(
                                  line['sub'] as String,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            line['amount'] as String,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Quick Add Buttons (+ Revenue / + Expense) if Open
            if (!isClosed) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        backgroundColor: AppColors.card,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => _showAddModal(context, EntryKind.revenue),
                      child: const Text('+ Revenue', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        backgroundColor: AppColors.card,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => _showAddModal(context, EntryKind.expense),
                      child: const Text('+ Expense', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // Row Navigation Button: All entries (Ledger)
            _buildNavRow(
              title: 'All entries',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CompanyLedgerPage()),
                );
              },
            ),
            const SizedBox(height: 10),

            // Row Navigation Button: Partners and split
            _buildNavRow(
              title: 'Partners and split',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PartnersSharePage()),
                );
              },
            ),
            const SizedBox(height: 20),

            // Bottom Primary Action: Close Month or See Payouts
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CloseMonthPage()),
                  );
                },
                child: Text(
                  isClosed ? 'See payouts for $monthLabel' : 'Close $monthLabel',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowRow(String label, double amount, double maxRev, String symbol, Color barColor, {bool isPositive = false, bool isNegative = false, bool isNet = false}) {
    final double pct = (amount / maxRev).clamp(0.02, 1.0);
    final String prefix = isNegative && amount > 0 ? '- ' : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isNet ? FontWeight.w800 : FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$prefix${CurrencyFormatter.format(amount, symbol: symbol)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isPositive ? AppColors.revenueGreen : (isNegative ? AppColors.expenseRed : AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.track,
              borderRadius: BorderRadius.circular(3),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: pct,
              child: Container(
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavRow({required String title, required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onTap: onTap,
        title: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textPrimary),
      ),
    );
  }
}
