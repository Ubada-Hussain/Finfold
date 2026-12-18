import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../providers/business_provider.dart';

class CloseMonthPage extends StatefulWidget {
  const CloseMonthPage({super.key});

  @override
  State<CloseMonthPage> createState() => _CloseMonthPageState();
}

class _CloseMonthPageState extends State<CloseMonthPage> {
  bool _confirmCheck = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BusinessProvider>(context);
    final isClosed = provider.isSelectedMonthClosed;
    final closedSnap = provider.currentClosedSnapshot;
    final calc = provider.currentCalculation;
    final symbol = provider.currencySymbol;
    final totalShare = provider.totalPartnerShare;
    final is100 = (totalShare - 100.0).abs() < 0.1;
    final hasData = provider.hasCurrentMonthData;

    final String monthLabel = isClosed ? (closedSnap?.label ?? 'Month') : 'October 2026';
    final String title = isClosed ? '$monthLabel payouts' : 'Close $monthLabel';

    String? blockMessage;
    if (!isClosed) {
      if (!hasData) {
        blockMessage = 'Add at least one entry before closing this month.';
      } else if (!is100) {
        blockMessage = 'Partner shares must add up to 100%. Fix them under Partners.';
      }
    }

    final canLock = !isClosed && blockMessage == null && _confirmCheck;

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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isClosed) ...[
              // Open month notice
              Text(
                'Locking freezes every number for $monthLabel. You can still add entries to the next month.',
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 16),

              // Summary Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildRow('Revenue', CurrencyFormatter.format(calc.revenue, symbol: symbol)),
                    _buildRow('Referral commissions', '- ${CurrencyFormatter.format(calc.commission, symbol: symbol)}'),
                    _buildRow('Expenses', '- ${CurrencyFormatter.format(calc.expense, symbol: symbol)}'),
                    _buildRow('Net profit', CurrencyFormatter.format(calc.netProfit, symbol: symbol)),
                    ...calc.deductions.map((d) => _buildRow(
                      d.rule.name,
                      '- ${CurrencyFormatter.format(d.amount, symbol: symbol)}',
                    )),
                    const Divider(color: AppColors.border, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Shared among partners',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                        Text(
                          CurrencyFormatter.format(calc.pool, symbol: symbol),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Partner Shares preview cards
              ...calc.partnerShares.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${p.partner.name}  ${p.partner.sharePct.toInt()}%',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                    Text(
                      CurrencyFormatter.format(p.amount, symbol: symbol),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 12),

              // Checked switch row
              Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  title: Text(
                    'I checked every entry for $monthLabel',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  value: _confirmCheck,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) => setState(() => _confirmCheck = val),
                ),
              ),

              if (blockMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.expenseRedLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.expenseRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          blockMessage,
                          style: const TextStyle(fontSize: 13, color: AppColors.expenseRed, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Lock button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canLock ? AppColors.primary : AppColors.chipBackground,
                    foregroundColor: canLock ? Colors.white : AppColors.textMuted,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: canLock
                      ? () {
                          provider.closeCurrentMonth();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Month closed and payouts locked successfully!')),
                          );
                        }
                      : null,
                  child: Text(
                    'Lock $monthLabel',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ] else if (closedSnap != null) ...[
              // Locked on pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.revenueGreenLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Locked on ${closedSnap.lockedOn}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.revenueGreen),
                ),
              ),
              const SizedBox(height: 16),

              // Summary Card with frozen numbers
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildRow('Revenue', CurrencyFormatter.format(closedSnap.revenue, symbol: symbol)),
                    _buildRow('Referral commissions', '- ${CurrencyFormatter.format(closedSnap.commission, symbol: symbol)}'),
                    _buildRow('Expenses', '- ${CurrencyFormatter.format(closedSnap.expense, symbol: symbol)}'),
                    _buildRow('Net profit', CurrencyFormatter.format(closedSnap.netProfit, symbol: symbol)),
                    const Divider(color: AppColors.border, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Shared among partners',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                        Text(
                          CurrencyFormatter.format(closedSnap.pool, symbol: symbol),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'PAYOUTS',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5),
              ),
              const SizedBox(height: 12),

              ...closedSnap.payouts.map((payout) {
                final isMe = payout.partnerId == 'p1';
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            payout.partnerName,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            CurrencyFormatter.format(payout.amount, symbol: symbol),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      if (isMe)
                        payout.isWithdrawn
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.revenueGreenLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Withdrawn to your personal money',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.revenueGreen),
                                ),
                              )
                            : SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () {
                                    provider.withdrawPartnerShare(closedSnap.monthKey, payout.partnerId);
                                  },
                                  child: const Text('Withdraw my share', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              )
                      else
                        payout.isPaid
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.revenueGreenLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Paid',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.revenueGreen),
                                ),
                              )
                            : SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () {
                                    provider.markPayoutPaid(closedSnap.monthKey, payout.partnerId);
                                  },
                                  child: const Text('Mark as paid', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 14),

              const Text(
                'Your own payout lands in your personal money as income, so both dashboards stay connected.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
