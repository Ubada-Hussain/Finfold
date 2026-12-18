class PartnerPayout {
  final String partnerId;
  final String partnerName;
  final double sharePct;
  final double amount;
  bool isPaid;
  bool isWithdrawn;

  PartnerPayout({
    required this.partnerId,
    required this.partnerName,
    required this.sharePct,
    required this.amount,
    this.isPaid = false,
    this.isWithdrawn = false,
  });
}

class ClosedMonthModel {
  final String monthKey; // e.g. "2026-09"
  final String label;    // e.g. "Sep 2026"
  final String lockedOn;
  final double revenue;
  final double commission;
  final double expense;
  final double netProfit;
  final double pool;
  final List<PartnerPayout> payouts;

  ClosedMonthModel({
    required this.monthKey,
    required this.label,
    required this.lockedOn,
    required this.revenue,
    required this.commission,
    required this.expense,
    required this.netProfit,
    required this.pool,
    required this.payouts,
  });
}
