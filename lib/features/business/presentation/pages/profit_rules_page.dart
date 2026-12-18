import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/models/profit_rule_model.dart';
import '../providers/business_provider.dart';
import 'partners_share_page.dart';

class ProfitRulesPage extends StatelessWidget {
  const ProfitRulesPage({super.key});

  void _showAddRuleSheet(BuildContext context) {
    final nameCtrl = TextEditingController(text: 'Reinvestment');
    final valCtrl = TextEditingController(text: '10');
    RuleType selectedType = RuleType.pctNet;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 24,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add Profit Rule Step',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Reserves are deducted in waterfall order before sharing profits.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 18),

                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Step Name (e.g. Tax, Emergency Fund)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'Rule Type',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('% of Net'),
                        selected: selectedType == RuleType.pctNet,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selectedType == RuleType.pctNet ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        onSelected: (_) => setSheetState(() => selectedType = RuleType.pctNet),
                      ),
                      ChoiceChip(
                        label: const Text('% of What is Left'),
                        selected: selectedType == RuleType.pctRemaining,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selectedType == RuleType.pctRemaining ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        onSelected: (_) => setSheetState(() => selectedType = RuleType.pctRemaining),
                      ),
                      ChoiceChip(
                        label: const Text('Fixed Amount'),
                        selected: selectedType == RuleType.fixed,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selectedType == RuleType.fixed ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        onSelected: (_) => setSheetState(() => selectedType = RuleType.fixed),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: valCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: selectedType == RuleType.fixed ? 'Amount' : 'Percentage (%)',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        final val = double.tryParse(valCtrl.text.trim());
                        if (name.isNotEmpty && val != null && val > 0) {
                          Provider.of<BusinessProvider>(context, listen: false).addRule(
                            ProfitRuleModel(
                              id: const Uuid().v4(),
                              name: name,
                              ruleType: selectedType,
                              value: val,
                            ),
                          );
                          Navigator.pop(ctx);
                        }
                      },
                      child: const Text('Add Step', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BusinessProvider>(context);
    final calc = provider.currentCalculation;
    final symbol = provider.currencySymbol;
    final rules = provider.rules;

    String hintText;
    if (calc.netProfit <= 0) {
      hintText = 'No profit this month, so nothing is allocated.';
    } else if (calc.pool == 0) {
      hintText = 'Your steps take everything. Partners get nothing.';
    } else {
      hintText = 'This is what partners divide by their shares.';
    }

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
        title: const Text(
          'Profit rules',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Net profit now Card
            Container(
              width: double.infinity,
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
                    'Net profit now (October 2026)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.format(calc.netProfit, symbol: symbol),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.8),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Revenue minus commissions minus expenses. Each step below takes its cut in order. What is left goes to partners.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Rules List
            ...List.generate(rules.length, (i) {
              final r = rules[i];
              final step = calc.deductions.firstWhere(
                (d) => d.rule.id == r.id,
                orElse: () => RuleDeductionResult(rule: r, amount: 0),
              );
              final isFirst = i == 0;
              final isLast = i == rules.length - 1;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Step number & reorder/delete actions
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.chipBackground,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Step ${i + 1}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                          color: isFirst ? AppColors.border : AppColors.textPrimary,
                          onPressed: isFirst ? null : () => provider.moveRule(i, -1),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                          color: isLast ? AppColors.border : AppColors.textPrimary,
                          onPressed: isLast ? null : () => provider.moveRule(i, 1),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.expenseRed),
                          onPressed: () => provider.removeRule(r.id),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Name input
                    TextFormField(
                      initialValue: r.name,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      onChanged: (val) => provider.updateRule(r.id, name: val.trim()),
                    ),
                    const SizedBox(height: 12),

                    // Rule type chips
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('% of net'),
                          selected: r.ruleType == RuleType.pctNet,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: r.ruleType == RuleType.pctNet ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          onSelected: (_) => provider.updateRule(r.id, ruleType: RuleType.pctNet),
                        ),
                        ChoiceChip(
                          label: const Text('% of left'),
                          selected: r.ruleType == RuleType.pctRemaining,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: r.ruleType == RuleType.pctRemaining ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          onSelected: (_) => provider.updateRule(r.id, ruleType: RuleType.pctRemaining),
                        ),
                        ChoiceChip(
                          label: const Text('Fixed amount'),
                          selected: r.ruleType == RuleType.fixed,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: r.ruleType == RuleType.fixed ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          onSelected: (_) => provider.updateRule(r.id, ruleType: RuleType.fixed),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Nudge buttons & Value input
                    Row(
                      children: [
                        IconButton.filledTonal(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.chipBackground,
                            foregroundColor: AppColors.textPrimary,
                            minimumSize: const Size(36, 36),
                          ),
                          icon: const Icon(Icons.remove, size: 18),
                          onPressed: r.value > 1
                              ? () => provider.updateRule(r.id, value: r.value - 1)
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              r.ruleType == RuleType.fixed
                                  ? CurrencyFormatter.format(r.value, symbol: symbol)
                                  : '${r.value.toInt()}%',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.chipBackground,
                            foregroundColor: AppColors.textPrimary,
                            minimumSize: const Size(36, 36),
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          onPressed: () => provider.updateRule(r.id, value: r.value + 1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Takes amount row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Takes', style: TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                        Text(
                          CurrencyFormatter.format(step.amount, symbol: symbol),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            // Add step button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  backgroundColor: AppColors.card,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: rules.length < 6 ? () => _showAddRuleSheet(context) : null,
                child: const Text('+ Add a step', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 18),

            // Left for partners Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Left for partners', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.format(calc.pool, symbol: symbol),
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.revenueGreen, letterSpacing: -0.6),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hintText,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Row navigation: Set each partner's share
            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PartnersSharePage()),
                  );
                },
                title: const Text(
                  'Set each partner\'s share',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: 14),

            const Text(
              'Closed months keep the numbers they had when locked. Changing rules only affects open months.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
