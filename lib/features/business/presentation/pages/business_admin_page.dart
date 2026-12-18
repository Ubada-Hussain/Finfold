import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';

// ============================================================================
// ADMIN DATA MODELS (MATCHING THE OFFICIAL FINFOLD BUSINESS ADMIN PROTOTYPE)
// ============================================================================

class AdminCompany {
  final int id;
  String name;
  String owner;
  String email;
  String created;
  List<Map<String, dynamic>> partners;
  String rules;
  int closed;
  double rev;
  String status; // 'active', 'suspended'
  bool frozen;

  AdminCompany({
    required this.id,
    required this.name,
    required this.owner,
    required this.email,
    required this.created,
    required this.partners,
    required this.rules,
    required this.closed,
    required this.rev,
    required this.status,
    this.frozen = false,
  });
}

class AdminUnlockRequest {
  final int id;
  String company;
  String month;
  String by;
  String reason;
  String status; // 'pending', 'approved', 'rejected'
  String note;

  AdminUnlockRequest({
    required this.id,
    required this.company,
    required this.month,
    required this.by,
    required this.reason,
    required this.status,
    this.note = '',
  });
}

class AdminDispute {
  final int id;
  String company;
  String between;
  String issue;
  String status; // 'open', 'reviewing', 'resolved'
  String notes;

  AdminDispute({
    required this.id,
    required this.company,
    required this.between,
    required this.issue,
    required this.status,
    this.notes = '',
  });
}

class AdminRuleStep {
  String kind; // 'pct', 'rest', 'fixed'
  String label;
  double value;

  AdminRuleStep({
    required this.kind,
    required this.label,
    required this.value,
  });

  Map<String, dynamic> toJson() => {'kind': kind, 'label': label, 'value': value};

  static AdminRuleStep fromJson(Map<String, dynamic> json) => AdminRuleStep(
        kind: json['kind'] as String,
        label: json['label'] as String,
        value: (json['value'] as num).toDouble(),
      );
}

class AdminRuleTemplate {
  final int id;
  String name;
  bool active;
  List<AdminRuleStep> steps;

  AdminRuleTemplate({
    required this.id,
    required this.name,
    required this.active,
    required this.steps,
  });

  String get summary => steps
      .map((s) => '${s.label} ${s.kind == "fixed" ? CurrencyFormatter.format(s.value, symbol: "PKR") : "${s.value.toInt()}%"}')
      .join(', ');
}

class AdminAuditLog {
  final int id;
  final String when;
  final String area; // 'company', 'unlock', 'dispute', 'template'
  final String what;

  AdminAuditLog({
    required this.id,
    required this.when,
    required this.area,
    required this.what,
  });
}

// ============================================================================
// FINFOLD BUSINESS ADMIN PAGE (FULL PROTOCOL IMPLEMENTATION)
// ============================================================================

class BusinessAdminPage extends StatefulWidget {
  const BusinessAdminPage({super.key});

  @override
  State<BusinessAdminPage> createState() => _BusinessAdminPageState();
}

class _BusinessAdminPageState extends State<BusinessAdminPage> {
  // Navigation & View State
  String _currentView = 'overview'; // 'overview', 'companies', 'unlocks', 'disputes', 'templates', 'audit'

  // Search & Filter States
  String _coSearch = '';
  String _coFilter = 'all'; // 'all', 'active', 'suspended'
  String _unFilter = 'pending'; // 'pending', 'approved', 'rejected', 'all'
  String _diFilter = 'all'; // 'all', 'open', 'reviewing', 'resolved'
  String _auFilter = 'all'; // 'all', 'unlock', 'company', 'dispute', 'template'

  // Master Seed Datasets (Direct from Finfold Admin Prototype)
  late List<AdminCompany> _companies;
  late List<AdminUnlockRequest> _unlocks;
  late List<AdminDispute> _disputes;
  late List<AdminRuleTemplate> _templates;
  late List<AdminAuditLog> _logs;

  @override
  void initState() {
    super.initState();
    _initSeedData();
  }

  void _initSeedData() {
    _companies = [
      AdminCompany(
        id: 1,
        name: 'Punchy',
        owner: 'You',
        email: 'owner@punchy.example.com',
        created: '2026-05-02',
        partners: [
          {'n': 'You', 'share': 50},
          {'n': 'Co-founder', 'share': 50}
        ],
        rules: 'Reserve 20%, Tax 5%',
        closed: 5,
        rev: 265000,
        status: 'active',
        frozen: false,
      ),
      AdminCompany(
        id: 2,
        name: 'Bluebird Creative',
        owner: 'Amna Siddiqui',
        email: 'amna@bluebird.example.com',
        created: '2026-04-11',
        partners: [
          {'n': 'Amna', 'share': 60},
          {'n': 'Rehan', 'share': 40}
        ],
        rules: 'Reserve 15%',
        closed: 6,
        rev: 520000,
        status: 'active',
        frozen: false,
      ),
      AdminCompany(
        id: 3,
        name: 'Kite Labs',
        owner: 'Shahzaib Khan',
        email: 'shahzaib@kitelabs.example.com',
        created: '2026-06-03',
        partners: [
          {'n': 'Shahzaib', 'share': 40},
          {'n': 'Ali', 'share': 30},
          {'n': 'Noor', 'share': 30}
        ],
        rules: 'Reserve 10%, Tax 4%',
        closed: 4,
        rev: 880000,
        status: 'active',
        frozen: false,
      ),
      AdminCompany(
        id: 4,
        name: 'Orbit Print',
        owner: 'Kamran Yousuf',
        email: 'kamran@orbitprint.example.com',
        created: '2026-07-20',
        partners: [
          {'n': 'Kamran', 'share': 100}
        ],
        rules: 'Reserve 25%',
        closed: 3,
        rev: 310000,
        status: 'active',
        frozen: false,
      ),
      AdminCompany(
        id: 5,
        name: 'Saffron Eats',
        owner: 'Mehwish Anwar',
        email: 'mehwish@saffron.example.com',
        created: '2026-08-09',
        partners: [
          {'n': 'Mehwish', 'share': 50},
          {'n': 'Adeel', 'share': 50}
        ],
        rules: 'Reserve 20%, Staff bonus 5,000',
        closed: 3,
        rev: 640000,
        status: 'suspended',
        frozen: true,
      ),
      AdminCompany(
        id: 6,
        name: 'Loom & Thread',
        owner: 'Rabia Hassan',
        email: 'rabia@loomthread.example.com',
        created: '2026-09-14',
        partners: [
          {'n': 'Rabia', 'share': 70},
          {'n': 'Sidra', 'share': 30}
        ],
        rules: 'Reserve 12%',
        closed: 2,
        rev: 190000,
        status: 'active',
        frozen: false,
      ),
      AdminCompany(
        id: 7,
        name: 'Pixel Mill',
        owner: 'Danish Rauf',
        email: 'danish@pixelmill.example.com',
        created: '2026-10-01',
        partners: [
          {'n': 'Danish', 'share': 50},
          {'n': 'Hania', 'share': 50}
        ],
        rules: 'Reserve 20%, Tax 5%',
        closed: 1,
        rev: 410000,
        status: 'active',
        frozen: false,
      ),
    ];

    _unlocks = [
      AdminUnlockRequest(
        id: 1,
        company: 'Kite Labs',
        month: 'October 2026',
        by: 'Ali',
        reason: 'A client refund arrived after we closed the month. We need to correct revenue.',
        status: 'pending',
      ),
      AdminUnlockRequest(
        id: 2,
        company: 'Saffron Eats',
        month: 'September 2026',
        by: 'Adeel',
        reason: 'Wrong commission percent was entered on one sale.',
        status: 'pending',
      ),
      AdminUnlockRequest(
        id: 3,
        company: 'Bluebird Creative',
        month: 'August 2026',
        by: 'Rehan',
        reason: 'Forgot to add an expense invoice.',
        status: 'rejected',
        note: 'Add it to the current month as a correction instead.',
      ),
    ];

    _disputes = [
      AdminDispute(
        id: 1,
        company: 'Saffron Eats',
        between: 'Mehwish vs Adeel',
        issue: 'Adeel says the September expenses include a personal purchase.',
        status: 'open',
      ),
      AdminDispute(
        id: 2,
        company: 'Kite Labs',
        between: 'Shahzaib vs Noor',
        issue: 'Noor disagrees with the 4% tax set-aside rule.',
        status: 'reviewing',
        notes: 'Asked both partners to agree on the rule in writing.',
      ),
      AdminDispute(
        id: 3,
        company: 'Pixel Mill',
        between: 'Danish vs Hania',
        issue: 'Share split was changed after month close.',
        status: 'resolved',
        notes: 'Month was locked, the change was only a draft. No action needed.',
      ),
    ];

    _templates = [
      AdminRuleTemplate(
        id: 1,
        name: 'Simple 50/50 startup',
        active: true,
        steps: [
          AdminRuleStep(kind: 'pct', label: 'Reserve', value: 20),
          AdminRuleStep(kind: 'pct', label: 'Tax set-aside', value: 5),
        ],
      ),
      AdminRuleTemplate(
        id: 2,
        name: 'Agency with staff bonus',
        active: true,
        steps: [
          AdminRuleStep(kind: 'pct', label: 'Reserve', value: 15),
          AdminRuleStep(kind: 'fixed', label: 'Staff bonus', value: 5000),
          AdminRuleStep(kind: 'rest', label: 'Growth fund', value: 10),
        ],
      ),
      AdminRuleTemplate(
        id: 3,
        name: 'Solo founder',
        active: false,
        steps: [
          AdminRuleStep(kind: 'pct', label: 'Reserve', value: 25),
        ],
      ),
    ];

    _logs = [
      AdminAuditLog(
        id: 1,
        when: '2026-11-24 10:12',
        area: 'company',
        what: 'Admin suspended Saffron Eats and froze payouts',
      ),
      AdminAuditLog(
        id: 2,
        when: '2026-11-18 16:40',
        area: 'dispute',
        what: 'Admin marked Pixel Mill dispute as resolved',
      ),
      AdminAuditLog(
        id: 3,
        when: '2026-11-09 12:05',
        area: 'unlock',
        what: 'Admin rejected the August 2026 unlock for Bluebird Creative',
      ),
    ];
  }

  void _addAuditLog(String area, String what) {
    final now = DateTime.now();
    final timeStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _logs.insert(0, AdminAuditLog(id: DateTime.now().millisecondsSinceEpoch, when: timeStr, area: area, what: what));
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ============================================================================
  // DRAWERS & MODALS
  // ============================================================================

  void _openCompanyDrawer(AdminCompany company) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(company.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      Text('Owner: ${company.owner} · ${company.email}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                  IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  _statusPill(company.status == 'active' ? 'Active' : 'Suspended', isGood: company.status == 'active'),
                  if (company.frozen) ...[
                    const SizedBox(width: 8),
                    _statusPill('Payouts frozen', isWarn: true),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                child: Column(
                  children: [
                    _kvRow('Profit rules', company.rules),
                    _kvRow('Closed months', '${company.closed} months'),
                    _kvRow('Last closed revenue', 'PKR ${company.rev.toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (m) => "${m[1]},")}'),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              const Text('Partners & Equity Shares', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              ...company.partners.map((p) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p['n'] as String, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        Text('${p['share']}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      ],
                    ),
                  )),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        setState(() {
                          final newStatus = company.status == 'active' ? 'suspended' : 'active';
                          company.status = newStatus;
                          _addAuditLog('company', 'Admin ${newStatus == "suspended" ? "suspended" : "reactivated"} ${company.name}');
                        });
                        setSheetState(() {});
                        _showToast('${company.name} ${company.status}');
                      },
                      child: Text(company.status == 'active' ? 'Suspend company' : 'Reactivate company', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        setState(() {
                          company.frozen = !company.frozen;
                          _addAuditLog('company', 'Admin ${company.frozen ? "froze" : "unfroze"} payouts for ${company.name}');
                        });
                        setSheetState(() {});
                        _showToast('Payouts ${company.frozen ? "frozen" : "unfrozen"} for ${company.name}');
                      },
                      child: Text(company.frozen ? 'Unfreeze payouts' : 'Freeze payouts', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openUnlockDrawer(AdminUnlockRequest req) {
    final noteCtrl = TextEditingController(text: req.note);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Unlock ${req.month}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      Text('${req.company} · asked by ${req.by}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                  IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const SizedBox(height: 12),
              _statusPill(
                req.status == 'pending' ? 'Pending' : (req.status == 'approved' ? 'Approved' : 'Rejected'),
                isGood: req.status == 'approved',
                isBad: req.status == 'rejected',
                isWarn: req.status == 'pending',
              ),
              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Reason given:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(req.reason, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              if (req.status != 'pending' && req.note.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Admin note:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(req.note, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              if (req.status == 'pending') ...[
                TextField(
                  controller: noteCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Note for the company (required)',
                    hintText: 'Why you approve or reject this request',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (noteCtrl.text.trim().isEmpty) {
                            _showToast('Write a note for the company first');
                            return;
                          }
                          setState(() {
                            req.status = 'approved';
                            req.note = noteCtrl.text.trim();
                            _addAuditLog('unlock', 'Admin approved the ${req.month} unlock for ${req.company}');
                          });
                          Navigator.pop(ctx);
                          _showToast('${req.month} unlock approved for ${req.company}');
                        },
                        child: const Text('Approve unlock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.expenseRed,
                          side: const BorderSide(color: AppColors.expenseRed),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (noteCtrl.text.trim().isEmpty) {
                            _showToast('Write a note for the company first');
                            return;
                          }
                          setState(() {
                            req.status = 'rejected';
                            req.note = noteCtrl.text.trim();
                            _addAuditLog('unlock', 'Admin rejected the ${req.month} unlock for ${req.company}');
                          });
                          Navigator.pop(ctx);
                          _showToast('${req.month} unlock rejected for ${req.company}');
                        },
                        child: const Text('Reject', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _openDisputeDrawer(AdminDispute dis) {
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dis.company, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                        Text(dis.between, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                    IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 12),
                _statusPill(
                  dis.status == 'open' ? 'Open' : (dis.status == 'reviewing' ? 'Reviewing' : 'Resolved'),
                  isBad: dis.status == 'open',
                  isWarn: dis.status == 'reviewing',
                  isGood: dis.status == 'resolved',
                ),
                const SizedBox(height: 14),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Dispute Issue:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(dis.issue, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (dis.notes.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Admin investigation notes:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(dis.notes, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Add an investigation note',
                    hintText: 'What you checked or decided',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        onPressed: () {
                          if (noteCtrl.text.trim().isNotEmpty) {
                            setState(() {
                              dis.notes = dis.notes.isEmpty ? noteCtrl.text.trim() : '${dis.notes} | ${noteCtrl.text.trim()}';
                              _addAuditLog('dispute', 'Admin added a note to the ${dis.company} dispute');
                            });
                            setSheetState(() {});
                            noteCtrl.clear();
                            _showToast('Note saved');
                          }
                        },
                        child: const Text('Save note', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        onPressed: () {
                          setState(() {
                            dis.status = 'reviewing';
                            _addAuditLog('dispute', 'Admin started reviewing the ${dis.company} dispute');
                          });
                          setSheetState(() {});
                          _showToast('Marked reviewing');
                        },
                        child: const Text('Reviewing'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.revenueGreen,
                          side: const BorderSide(color: AppColors.revenueGreen),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          setState(() {
                            dis.status = 'resolved';
                            _addAuditLog('dispute', 'Admin marked the ${dis.company} dispute as resolved');
                          });
                          setSheetState(() {});
                          _showToast('Marked resolved');
                        },
                        child: const Text('Resolved'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openTemplateEditor({AdminRuleTemplate? existing}) {
    final bool isEdit = existing != null;
    final nameCtrl = TextEditingController(text: isEdit ? existing.name : 'New template');
    final List<AdminRuleStep> steps = isEdit
        ? existing.steps.map((s) => AdminRuleStep(kind: s.kind, label: s.label, value: s.value)).toList()
        : [AdminRuleStep(kind: 'pct', label: 'Reserve', value: 10)];
    bool active = isEdit ? existing.active : true;
    String newKind = 'pct';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          // Calculate preview on PKR 100,000
          double net = 100000;
          double left = net;
          final previewRows = <Map<String, String>>[];
          for (var s in steps) {
            double amt = 0;
            if (s.kind == 'pct') {
              amt = (net * s.value / 100);
            } else if (s.kind == 'rest') {
              amt = (left * s.value / 100);
            } else {
              amt = s.value;
            }
            if (amt > left) amt = left;
            left -= amt;
            previewRows.add({'label': s.label, 'amt': CurrencyFormatter.format(amt, symbol: 'PKR')});
          }
          previewRows.add({'label': 'Left for partners', 'amt': CurrencyFormatter.format(left, symbol: 'PKR')});

          return Padding(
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(isEdit ? 'Edit Template' : 'New Template', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Template Name', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),

                  const Text('Steps, applied in order to the net profit:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),

                  ...List.generate(steps.length, (i) {
                    final st = steps[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              initialValue: st.label,
                              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                              onChanged: (v) => st.label = v,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              initialValue: st.value.toInt().toString(),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                              onChanged: (v) {
                                st.value = double.tryParse(v) ?? 0;
                                setSheetState(() {});
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expenseRed, size: 20),
                            onPressed: () {
                              setSheetState(() => steps.removeAt(i));
                            },
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('% of net'),
                        selected: newKind == 'pct',
                        onSelected: (_) => setSheetState(() => newKind = 'pct'),
                      ),
                      ChoiceChip(
                        label: const Text('% of left'),
                        selected: newKind == 'rest',
                        onSelected: (_) => setSheetState(() => newKind = 'rest'),
                      ),
                      ChoiceChip(
                        label: const Text('Fixed PKR'),
                        selected: newKind == 'fixed',
                        onSelected: (_) => setSheetState(() => newKind = 'fixed'),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                        onPressed: () {
                          setSheetState(() => steps.add(AdminRuleStep(kind: newKind, label: 'New step', value: newKind == 'fixed' ? 1000 : 5)));
                        },
                        icon: const Icon(Icons.add, size: 16, color: Colors.white),
                        label: const Text('Add step', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  const Text('Preview on net profit of PKR 100,000', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Column(
                      children: previewRows
                          .map((pr) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(pr['label']!, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                                    Text(pr['amt']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: () {
                            final name = nameCtrl.text.trim();
                            if (name.isEmpty) {
                              _showToast('Give the template a name');
                              return;
                            }
                            setState(() {
                              if (isEdit) {
                                existing.name = name;
                                existing.active = active;
                                existing.steps = steps;
                                _addAuditLog('template', 'Admin updated the template $name');
                              } else {
                                final tpl = AdminRuleTemplate(id: DateTime.now().millisecondsSinceEpoch, name: name, active: true, steps: steps);
                                _templates.add(tpl);
                                _addAuditLog('template', 'Admin created the template $name');
                              }
                            });
                            Navigator.pop(ctx);
                            _showToast('Template saved');
                          },
                          child: const Text('Save template', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () {
                          setSheetState(() => active = !active);
                        },
                        child: Text(active ? 'Hide from companies' : 'Show to companies'),
                      ),
                    ],
                  ),
                  if (isEdit) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.expenseRed, side: const BorderSide(color: AppColors.expenseRed)),
                      onPressed: () {
                        setState(() {
                          _templates.removeWhere((t) => t.id == existing.id);
                          _addAuditLog('template', 'Admin deleted the template ${existing.name}');
                        });
                        Navigator.pop(ctx);
                        _showToast('Template deleted');
                      },
                      child: const Text('Delete template'),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================================
  // MAIN BUILDER
  // ============================================================================

  @override
  Widget build(BuildContext context) {
    final pendingUnlocksCount = _unlocks.where((u) => u.status == 'pending').length;
    final openDisputesCount = _disputes.where((d) => d.status != 'resolved').length;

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Finfold Admin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.3),
            ),
            Text(
              _getTitleForView(_currentView),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: const CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: Text('AD', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Nav Tabs Header (Scrollable)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border(bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.6))),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _navTab('overview', 'Overview'),
                  _navTab('companies', 'Companies'),
                  _navTab('unlocks', 'Unlocks', badge: pendingUnlocksCount > 0 ? '$pendingUnlocksCount' : null),
                  _navTab('disputes', 'Disputes', badge: openDisputesCount > 0 ? '$openDisputesCount' : null),
                  _navTab('templates', 'Rule templates'),
                  _navTab('audit', 'Audit log'),
                ],
              ),
            ),
          ),

          // Main View Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: _buildCurrentViewContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentViewContent() {
    switch (_currentView) {
      case 'overview':
        return _buildOverviewView();
      case 'companies':
        return _buildCompaniesView();
      case 'unlocks':
        return _buildUnlocksView();
      case 'disputes':
        return _buildDisputesView();
      case 'templates':
        return _buildTemplatesView();
      case 'audit':
        return _buildAuditView();
      default:
        return _buildOverviewView();
    }
  }

  // ============================================================================
  // 1. OVERVIEW VIEW
  // ============================================================================

  Widget _buildOverviewView() {
    final double totalRev = _companies.fold(0.0, (s, c) => s + c.rev);
    final int suspendedCount = _companies.where((c) => c.status == 'suspended').length;
    final int pendingUnlocks = _unlocks.where((u) => u.status == 'pending').length;
    final int openDisputes = _disputes.where((d) => d.status != 'resolved').length;
    final double maxRev = _companies.fold(1.0, (m, c) => c.rev > m ? c.rev : m);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4 KPI Cards
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.45,
          children: [
            _kpiCard('Companies', '${_companies.length}', '$suspendedCount suspended'),
            _kpiCard('Revenue in closed months', CurrencyFormatter.format(totalRev, symbol: 'PKR'), 'all companies, PKR'),
            _kpiCard('Unlock requests', '$pendingUnlocks', 'waiting for a decision', isAmber: pendingUnlocks > 0),
            _kpiCard('Open disputes', '$openDisputes', 'partners disagree', isRed: openDisputes > 0),
          ],
        ),
        const SizedBox(height: 20),

        // Closed-month revenue by company Bar Chart
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Closed-month revenue by company', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 14),
              ..._companies.map((c) {
                final double ratio = (c.rev / maxRev).clamp(0.05, 1.0);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    children: [
                      SizedBox(width: 100, child: Text(c.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(color: AppColors.track, borderRadius: BorderRadius.circular(5)),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: ratio,
                            child: Container(
                              decoration: BoxDecoration(color: AppColors.brandOrange, borderRadius: BorderRadius.circular(5)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 75,
                        child: Text(
                          CurrencyFormatter.format(c.rev, symbol: ''),
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Latest admin actions
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Latest admin actions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              ..._logs.take(4).map((log) => Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(log.when, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(log.what, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _noteBanner('Privacy rule: admins see totals of closed months only. Individual revenue, expense and commission entries stay inside the company.'),
      ],
    );
  }

  // ============================================================================
  // 2. COMPANIES VIEW
  // ============================================================================

  Widget _buildCompaniesView() {
    final filtered = _companies.where((c) {
      if (_coFilter != 'all' && c.status != _coFilter) return false;
      if (_coSearch.isNotEmpty) {
        final q = _coSearch.toLowerCase();
        return c.name.toLowerCase().contains(q) || c.owner.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search & Filter Chips
        TextField(
          decoration: InputDecoration(
            hintText: 'Search company or owner...',
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
          ),
          onChanged: (v) => setState(() => _coSearch = v.trim()),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            _chip('All', _coFilter == 'all', () => setState(() => _coFilter = 'all')),
            const SizedBox(width: 8),
            _chip('Active', _coFilter == 'active', () => setState(() => _coFilter = 'active')),
            const SizedBox(width: 8),
            _chip('Suspended', _coFilter == 'suspended', () => setState(() => _coFilter = 'suspended')),
          ],
        ),
        const SizedBox(height: 16),

        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28.0),
            child: Center(child: Text('No companies match.', style: TextStyle(color: AppColors.textMuted))),
          )
        else
          ...filtered.map((c) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  onTap: () => _openCompanyDrawer(c),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      _statusPill(c.status == 'active' ? 'Active' : 'Suspended', isGood: c.status == 'active'),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Owner: ${c.owner} · ${c.partners.length} partners', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        Text('Closed revenue: PKR ${CurrencyFormatter.format(c.rev, symbol: "")}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                ),
              )),
      ],
    );
  }

  // ============================================================================
  // 3. UNLOCK REQUESTS VIEW
  // ============================================================================

  Widget _buildUnlocksView() {
    final filtered = _unlocks.where((u) {
      if (_unFilter != 'all' && u.status != _unFilter) return false;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _chip('Pending', _unFilter == 'pending', () => setState(() => _unFilter = 'pending')),
            const SizedBox(width: 8),
            _chip('Approved', _unFilter == 'approved', () => setState(() => _unFilter = 'approved')),
            const SizedBox(width: 8),
            _chip('Rejected', _unFilter == 'rejected', () => setState(() => _unFilter = 'rejected')),
            const SizedBox(width: 8),
            _chip('All', _unFilter == 'all', () => setState(() => _unFilter = 'all')),
          ],
        ),
        const SizedBox(height: 16),

        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28.0),
            child: Center(child: Text('Nothing in this list.', style: TextStyle(color: AppColors.textMuted))),
          )
        else
          ...filtered.map((u) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${u.company} · ${u.month}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                        _statusPill(
                          u.status == 'pending' ? 'Pending' : (u.status == 'approved' ? 'Approved' : 'Rejected'),
                          isGood: u.status == 'approved',
                          isBad: u.status == 'rejected',
                          isWarn: u.status == 'pending',
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(u.reason, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _openUnlockDrawer(u),
                        child: Text(u.status == 'pending' ? 'Review request' : 'View details', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              )),
        const SizedBox(height: 10),
        _noteBanner('A closed month is locked so partners cannot change the numbers after the split. Unlocking it is an exception, and every decision is written to the audit log.'),
      ],
    );
  }

  // ============================================================================
  // 4. DISPUTES VIEW
  // ============================================================================

  Widget _buildDisputesView() {
    final filtered = _disputes.where((d) {
      if (_diFilter != 'all' && d.status != _diFilter) return false;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _chip('All', _diFilter == 'all', () => setState(() => _diFilter = 'all')),
            const SizedBox(width: 8),
            _chip('Open', _diFilter == 'open', () => setState(() => _diFilter = 'open')),
            const SizedBox(width: 8),
            _chip('Reviewing', _diFilter == 'reviewing', () => setState(() => _diFilter = 'reviewing')),
            const SizedBox(width: 8),
            _chip('Resolved', _diFilter == 'resolved', () => setState(() => _diFilter = 'resolved')),
          ],
        ),
        const SizedBox(height: 16),

        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28.0),
            child: Center(child: Text('Nothing in this list.', style: TextStyle(color: AppColors.textMuted))),
          )
        else
          ...filtered.map((d) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(d.company, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                        _statusPill(
                          d.status == 'open' ? 'Open' : (d.status == 'reviewing' ? 'Reviewing' : 'Resolved'),
                          isBad: d.status == 'open',
                          isWarn: d.status == 'reviewing',
                          isGood: d.status == 'resolved',
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(d.between, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(d.issue, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _openDisputeDrawer(d),
                        child: const Text('View dispute', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  // ============================================================================
  // 5. RULE TEMPLATES VIEW
  // ============================================================================

  Widget _buildTemplatesView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Starter rules offered to companies during profit setup.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => _openTemplateEditor(),
              icon: const Icon(Icons.add, size: 16, color: Colors.white),
              label: const Text('New template', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 16),

        ..._templates.map((t) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      _statusPill(t.active ? 'Active' : 'Hidden', isGood: t.active),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(t.summary, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        onPressed: () => _openTemplateEditor(existing: t),
                        child: const Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        onPressed: () {
                          final duplicate = AdminRuleTemplate(
                            id: DateTime.now().millisecondsSinceEpoch,
                            name: '${t.name} (copy)',
                            active: false,
                            steps: t.steps.map((s) => AdminRuleStep(kind: s.kind, label: s.label, value: s.value)).toList(),
                          );
                          setState(() {
                            _templates.add(duplicate);
                            _addAuditLog('template', 'Admin duplicated the template ${t.name}');
                          });
                          _showToast('Duplicated as hidden copy');
                        },
                        child: const Text('Duplicate', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            )),
      ],
    );
  }

  // ============================================================================
  // 6. AUDIT LOG VIEW
  // ============================================================================

  Widget _buildAuditView() {
    final filtered = _logs.where((l) {
      if (_auFilter != 'all' && l.area != _auFilter) return false;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _chip('All', _auFilter == 'all', () => setState(() => _auFilter = 'all')),
            const SizedBox(width: 6),
            _chip('Unlocks', _auFilter == 'unlock', () => setState(() => _auFilter = 'unlock')),
            const SizedBox(width: 6),
            _chip('Companies', _auFilter == 'company', () => setState(() => _auFilter = 'company')),
            const SizedBox(width: 6),
            _chip('Disputes', _auFilter == 'dispute', () => setState(() => _auFilter = 'dispute')),
            const SizedBox(width: 6),
            _chip('Templates', _auFilter == 'template', () => setState(() => _auFilter = 'template')),
          ],
        ),
        const SizedBox(height: 16),

        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28.0),
            child: Center(child: Text('No events in this area.', style: TextStyle(color: AppColors.textMuted))),
          )
        else
          Container(
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, index) => const Divider(color: AppColors.border, height: 1),
              itemBuilder: (context, i) {
                final log = filtered[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(log.when, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10),
                      _statusPill(log.area.toUpperCase()),
                      const SizedBox(width: 10),
                      Expanded(child: Text(log.what, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
                    ],
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 14),
        _noteBanner('The log cannot be edited or deleted. It exists so a disagreement between partners can always be traced.'),
      ],
    );
  }

  // ============================================================================
  // REUSABLE HELPER WIDGETS
  // ============================================================================

  Widget _navTab(String key, String label, {String? badge}) {
    final isSelected = _currentView == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.brandOrange : AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(badge, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ],
        ),
        selected: isSelected,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        showCheckmark: false,
        onSelected: (_) => setState(() => _currentView = key),
      ),
    );
  }

  Widget _chip(String label, bool isSelected, VoidCallback onSelected) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
      ),
      showCheckmark: false,
      onSelected: (_) => onSelected(),
    );
  }

  Widget _kpiCard(String label, String value, String hint, {bool isAmber = false, bool isRed = false}) {
    Color valColor = AppColors.textPrimary;
    if (isAmber) valColor = AppColors.warnAmber;
    if (isRed) valColor = AppColors.expenseRed;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: valColor, letterSpacing: -0.5)),
          const SizedBox(height: 2),
          Text(hint, style: const TextStyle(fontSize: 11, color: AppColors.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _statusPill(String text, {bool isGood = false, bool isBad = false, bool isWarn = false}) {
    Color bg = AppColors.chipBackground;
    Color fg = AppColors.textPrimary;

    if (isGood) {
      bg = AppColors.revenueGreenLight;
      fg = AppColors.revenueGreen;
    } else if (isBad) {
      bg = AppColors.expenseRedLight;
      fg = AppColors.expenseRed;
    } else if (isWarn) {
      bg = AppColors.warnAmberLight;
      fg = AppColors.warnAmber;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg)),
    );
  }

  Widget _kvRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _noteBanner(String note) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(note, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
    );
  }

  String _getTitleForView(String view) {
    switch (view) {
      case 'overview':
        return 'Overview';
      case 'companies':
        return 'Companies';
      case 'unlocks':
        return 'Month unlock requests';
      case 'disputes':
        return 'Disputes';
      case 'templates':
        return 'Profit rule templates';
      case 'audit':
        return 'Audit log';
      default:
        return 'Admin';
    }
  }
}
