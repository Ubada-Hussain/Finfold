import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/models/company_entry_model.dart';

class CompanyAddFields extends StatefulWidget {
  final EntryKind entryKind;
  final double currentAmount;
  final String currencySymbol;
  final Function(String? referrerName, double? commissionPct) onReferrerDataChanged;

  const CompanyAddFields({
    super.key,
    required this.entryKind,
    required this.currentAmount,
    this.currencySymbol = 'Rs',
    required this.onReferrerDataChanged,
  });

  @override
  State<CompanyAddFields> createState() => _CompanyAddFieldsState();
}

class _CompanyAddFieldsState extends State<CompanyAddFields> {
  bool _hasReferrer = false;
  final TextEditingController _referrerController = TextEditingController();
  double _commissionPct = 10.0;

  @override
  void dispose() {
    _referrerController.dispose();
    super.dispose();
  }

  void _notifyParent() {
    if (_hasReferrer && _referrerController.text.trim().isNotEmpty) {
      widget.onReferrerDataChanged(_referrerController.text.trim(), _commissionPct);
    } else {
      widget.onReferrerDataChanged(null, null);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only show referral options for Revenue
    if (widget.entryKind != EntryKind.revenue) {
      return const SizedBox.shrink();
    }

    final double commissionAmount = (widget.currentAmount * _commissionPct / 100);
    final double netAmount = widget.currentAmount - commissionAmount;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Referred by someone?',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  Text(
                    'Deduct client finder / referral cut',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Switch(
                value: _hasReferrer,
                activeThumbColor: AppColors.brandOrange,
                activeTrackColor: AppColors.brandOrange.withValues(alpha: 0.3),
                onChanged: (val) {
                  setState(() => _hasReferrer = val);
                  _notifyParent();
                },
              ),
            ],
          ),

          if (_hasReferrer) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _referrerController,
              decoration: const InputDecoration(
                labelText: 'Referrer Partner / Person',
                hintText: 'e.g. Saad Ali',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              onChanged: (_) => _notifyParent(),
            ),
            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Commission Rate', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                Text(
                  '${_commissionPct.toInt()}%',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.brandOrange),
                ),
              ],
            ),
            Slider(
              value: _commissionPct,
              min: 1,
              max: 50,
              divisions: 49,
              activeColor: AppColors.brandOrange,
              onChanged: (val) {
                setState(() => _commissionPct = val);
                _notifyParent();
              },
            ),

            // Live Commission Preview Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF4ED),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.brandOrange.withValues(alpha: 0.25)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Payout to ${_referrerController.text.trim().isEmpty ? "Referrer" : _referrerController.text.trim()}:',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        CurrencyFormatter.format(commissionAmount, symbol: widget.currencySymbol),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.brandOrange),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Retained by Company:',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      Text(
                        CurrencyFormatter.format(netAmount, symbol: widget.currencySymbol),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.revenueGreen),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
