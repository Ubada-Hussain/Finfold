enum EntryKind { revenue, expense }

class CompanyEntryModel {
  final String id;
  final String label;
  final double amount;
  final EntryKind kind;
  final String category;
  final DateTime date;
  final String? referrerName;
  final double? commissionPct;

  CompanyEntryModel({
    required this.id,
    required this.label,
    required this.amount,
    required this.kind,
    required this.category,
    required this.date,
    this.referrerName,
    this.commissionPct,
  });

  double get commissionAmount {
    if (kind == EntryKind.revenue && commissionPct != null && commissionPct! > 0) {
      return (amount * commissionPct! / 100);
    }
    return 0.0;
  }
}
