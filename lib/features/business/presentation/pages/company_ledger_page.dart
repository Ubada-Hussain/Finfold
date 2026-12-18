import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/models/company_entry_model.dart';
import '../providers/business_provider.dart';

class CompanyLedgerPage extends StatefulWidget {
  const CompanyLedgerPage({super.key});

  @override
  State<CompanyLedgerPage> createState() => _CompanyLedgerPageState();
}

class _CompanyLedgerPageState extends State<CompanyLedgerPage> {
  String _activeFilter = 'all'; // 'all', 'revenue', 'expense'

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
                    subtitle: const Text('Deduct referral commission', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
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

  void _showEntryDetailSheet(BuildContext context, CompanyEntryModel entry, bool isMonthLocked) {
    final provider = Provider.of<BusinessProvider>(context, listen: false);
    final symbol = provider.currencySymbol;
    final isRevenue = entry.kind == EntryKind.revenue;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isRevenue ? AppColors.revenueGreenLight : AppColors.expenseRedLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isRevenue ? 'Revenue • ${entry.category}' : 'Expense • ${entry.category}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isRevenue ? AppColors.revenueGreen : AppColors.expenseRed,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Text(
                entry.label,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${isRevenue ? "+" : "-"} ${CurrencyFormatter.format(entry.amount, symbol: symbol)}',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: isRevenue ? AppColors.revenueGreen : AppColors.expenseRed,
                ),
              ),
              const SizedBox(height: 20),
              const Divider(color: AppColors.border),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Date', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  Text(
                    '${entry.date.day.toString().padLeft(2, '0')}/${entry.date.month.toString().padLeft(2, '0')}/${entry.date.year}',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 14),
                  ),
                ],
              ),

              if (entry.referrerName != null && entry.referrerName!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Referrer Partner', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    Text(
                      entry.referrerName!,
                      style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Commission Cut', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    Text(
                      '- ${CurrencyFormatter.format(entry.commissionAmount, symbol: symbol)} (${entry.commissionPct?.toInt()}%)',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.warnAmber, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Net Retained', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    Text(
                      CurrencyFormatter.format(entry.amount - entry.commissionAmount, symbol: symbol),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.revenueGreen, fontSize: 14),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 28),

              if (isMonthLocked)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      '🔒 Locked month (Entry cannot be modified)',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.expenseRed,
                      side: const BorderSide(color: AppColors.expenseRed),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      provider.deleteEntry(entry.id);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Entry deleted from ledger')),
                      );
                    },
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Delete Entry', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BusinessProvider>(context);
    final symbol = provider.currencySymbol;
    final isLocked = provider.isSelectedMonthClosed;
    final String title = isLocked ? 'September 2026 entries' : 'October 2026 entries';

    final filteredEntries = provider.entries.where((e) {
      if (_activeFilter == 'revenue') return e.kind == EntryKind.revenue;
      if (_activeFilter == 'expense') return e.kind == EntryKind.expense;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Revenue', 'revenue'),
                const SizedBox(width: 8),
                _buildFilterChip('Expenses', 'expense'),
              ],
            ),
          ),

          if (isLocked)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.revenueGreenLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_rounded, size: 14, color: AppColors.revenueGreen),
                    SizedBox(width: 6),
                    Text('Locked. Entries can\'t be changed.', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.revenueGreen)),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 6),

          // Entries List
          Expanded(
            child: filteredEntries.isEmpty
                ? Center(
                    child: Text(
                      isLocked ? 'This month is locked. Its numbers are saved in the closing snapshot.' : 'No entries yet. Add your first revenue or expense.',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: filteredEntries.length,
                    itemBuilder: (context, index) {
                      final entry = filteredEntries[index];
                      final isRev = entry.kind == EntryKind.revenue;
                      final String dateStr = '${entry.date.day.toString().padLeft(2, '0')}/${entry.date.month.toString().padLeft(2, '0')}';
                      final String subText = isRev
                          ? (entry.referrerName != null
                              ? '$dateStr · Referred by ${entry.referrerName} (${entry.commissionPct?.toInt()}%)'
                              : '$dateStr · Revenue')
                          : '$dateStr · ${entry.category}';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          onTap: () => _showEntryDetailSheet(context, entry, isLocked),
                          title: Text(
                            entry.label,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 3.0),
                            child: Text(
                              subText,
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ),
                          trailing: Text(
                            '${isRev ? "+" : "-"} ${CurrencyFormatter.format(entry.amount, symbol: symbol)}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isRev ? AppColors.revenueGreen : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Bottom Action Footer (+ Revenue / + Expense) if Open
          if (!isLocked)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.5))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () => _showAddModal(context, EntryKind.revenue),
                        child: const Text('+ Revenue', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          backgroundColor: AppColors.card,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () => _showAddModal(context, EntryKind.expense),
                        child: const Text('+ Expense', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final isSelected = _activeFilter == key;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
      ),
      showCheckmark: false,
      onSelected: (_) => setState(() => _activeFilter = key),
    );
  }
}
