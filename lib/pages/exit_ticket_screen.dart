import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../models/dummy_data.dart';

// ══════════════════════════════════════════════════════════
// 1.  TEACHER DASHBOARD
// ══════════════════════════════════════════════════════════
class ExitTicketScreen extends StatefulWidget {
  const ExitTicketScreen({super.key});
  @override
  State<ExitTicketScreen> createState() => _ExitTicketScreenState();
}

class _ExitTicketScreenState extends State<ExitTicketScreen> {
  String _filter = 'All';
  final _tabs = ['All', 'Draft', 'Active', 'Ended', 'Archived'];

  ExitTicketModel? get _active {
    try { return DummyData.exitTickets.firstWhere((t) => t.status == 'Active'); }
    catch (_) { return null; }
  }

  List<ExitTicketModel> get _list => _filter == 'All'
      ? DummyData.exitTickets
      : DummyData.exitTickets.where((t) => t.status == _filter).toList();

  int _cnt(String s) => s == 'All'
      ? DummyData.exitTickets.length
      : DummyData.exitTickets.where((t) => t.status == s).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Exit Ticket',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton.icon(
              onPressed: _goCreate,
              icon: const Icon(Icons.add_rounded, size: 14),
              label: const Text('Create Exit Ticket',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _activeBanner(),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                child: Row(children: ['Draft', 'Active', 'Ended', 'Archived'].map((s) {
                  Color c;
                  IconData ic;
                  switch (s) {
                    case 'Active': c = AppTheme.success; ic = Icons.play_circle_outline_rounded; break;
                    case 'Ended': c = AppTheme.warning; ic = Icons.stop_circle_outlined; break;
                    case 'Archived': c = AppTheme.primary; ic = Icons.archive_outlined; break;
                    default: c = AppTheme.textLight; ic = Icons.edit_note_rounded;
                  }
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.divider),
                      ),
                      child: Column(children: [
                        Text('${_cnt(s)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: c)),
                        const SizedBox(height: 1),
                        Text(s, style: const TextStyle(fontSize: 9, color: AppTheme.textLight)),
                        const SizedBox(height: 2),
                        Icon(ic, color: c, size: 14),
                      ]),
                    ),
                  );
                }).toList()),
              ),
              // Filter tabs
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: _tabs.map((t) {
                    final sel = _filter == t;
                    return GestureDetector(
                      onTap: () => setState(() => _filter = t),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 22),
                        padding: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(
                                color: sel ? AppTheme.primary : Colors.transparent, width: 2))),
                        child: Text(t,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                                color: sel ? AppTheme.primary : AppTheme.textMedium)),
                      ),
                    );
                  }).toList()),
                ),
              ),
              const Divider(height: 1, indent: 14, endIndent: 14),
              const SizedBox(height: 8),
              _list.isEmpty
                  ? _empty()
                  : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
                itemCount: _list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _card(_list[i]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _activeBanner() {
    final a = _active;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: a != null ? Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Exit Ticket in Progress', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600)),
              Text(a.title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
            ])),
            IconButton(icon: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 20), onPressed: () {}),
            IconButton(icon: const Icon(Icons.visibility_rounded, color: Colors.white, size: 20), onPressed: () {}),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _bs('Questions', '${a.questions.length}'),
            _vd(), _bs('Responses', '${a.responses}'),
            _vd(), _bs('Attendance', '${a.attendance} students'),
            _vd(), _bs('Join Code', a.joinCode),
          ]),
        ],
      ) : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.receipt_long_outlined, color: Colors.white, size: 18)),
            const SizedBox(width: 10),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('No Exit Ticket Active', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
              SizedBox(height: 2),
              Text('Create or launch an exit ticket to begin', style: TextStyle(color: Colors.white70, fontSize: 11)),
            ])),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _bs('Questions', '0'), _vd(), _bs('Responses', '0'),
            _vd(), _bs('Attendance', '0 students'), _vd(), _bs('Join Code', '----'),
          ]),
        ],
      ),
    );
  }

  Widget _bs(String l, String v) => Expanded(child: Column(children: [
    Text(l, style: const TextStyle(color: Colors.white70, fontSize: 9)),
    const SizedBox(height: 1),
    Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
  ]));

  Widget _vd() => Container(height: 26, width: 1, color: Colors.white.withOpacity(0.25));

  Widget _card(ExitTicketModel t) {
    Color sc;
    switch (t.status) {
      case 'Active': sc = AppTheme.success; break;
      case 'Archived': sc = AppTheme.primary; break;
      case 'Draft': sc = AppTheme.textLight; break;
      default: sc = AppTheme.warning;
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.divider)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(t.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: sc.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: sc.withOpacity(0.3))),
            child: Text(t.status, style: TextStyle(fontSize: 10, color: sc, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 4),
        Text('${t.questions.length} questions • ${t.responses} responses',
            style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
        const SizedBox(height: 5),
        Wrap(spacing: 14, children: [
          _meta(Icons.quiz_outlined, '${t.questions.length} questions'),
          _meta(Icons.people_outline_rounded, '${t.responses} responses'),
          _meta(Icons.key_outlined, 'Code: ${t.joinCode}'),
        ]),

        // ── Draft ticket actions: Edit + Launch ──────────────
        if (t.status == 'Draft') ...[
          const SizedBox(height: 12),
          Row(children: [
            _actBtn('Edit', Icons.edit_outlined, AppTheme.textMedium, () {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Edit triggered'), behavior: SnackBarBehavior.floating));
            }),
            const SizedBox(width: 8),
            _actBtn('Launch', Icons.play_arrow_rounded, AppTheme.primary, () {
              _launchDraft(t);
            }),
          ]),
        ],

        // ── Active ticket actions: End ONLY ──────────────────
        if (t.status == 'Active') ...[
          const SizedBox(height: 12),
          Row(children: [
            _actBtn('End', Icons.stop_rounded, AppTheme.error, () => _endTicket(t)),
          ]),
        ],

        // ── Ended ticket actions: View Responses + Archive ───
        if (t.status == 'Ended') ...[
          const SizedBox(height: 12),
          Row(children: [
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Viewing responses...'), behavior: SnackBarBehavior.floating)),
              icon: const Icon(Icons.visibility_outlined, size: 13, color: AppTheme.primary),
              label: const Text('View Responses', style: TextStyle(color: AppTheme.primary, fontSize: 11)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                side: BorderSide(color: AppTheme.primary.withOpacity(0.4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => _confirmArchive(t),
              icon: const Icon(Icons.archive_outlined, size: 13, color: AppTheme.primary),
              label: const Text('Archive', style: TextStyle(color: AppTheme.primary, fontSize: 11)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                side: BorderSide(color: AppTheme.primary.withOpacity(0.4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ]),
        ],

        // ── Archived ticket actions: Delete Permanently ──────
        if (t.status == 'Archived') ...[
          const SizedBox(height: 12),
          Row(children: [
            OutlinedButton.icon(
              onPressed: () => _confirmDelete(t),
              icon: const Icon(Icons.delete_forever_rounded, size: 13, color: AppTheme.error),
              label: const Text('Delete Permanently', style: TextStyle(color: AppTheme.error, fontSize: 11)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                side: BorderSide(color: AppTheme.error.withOpacity(0.4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _meta(IconData ic, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(ic, size: 11, color: AppTheme.textLight),
    const SizedBox(width: 3),
    Text(t, style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
  ]);

  Widget _actBtn(String label, IconData ic, Color c, VoidCallback onPressed) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(ic, size: 13, color: c),
    label: Text(label, style: TextStyle(color: c, fontSize: 11)),
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      side: BorderSide(color: c.withOpacity(0.4)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
  );

  // ── Launch a Draft ticket ────────────────────────────────
  void _launchDraft(ExitTicketModel ticket) {
    final code = _genCode();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.rocket_launch_rounded, color: AppTheme.primary, size: 28),
            ),
            const SizedBox(height: 14),
            const Text('Launch Exit Ticket?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
            const SizedBox(height: 8),
            const Text('This will make the exit ticket active and generate a join code for students.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: AppTheme.divider),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    foregroundColor: AppTheme.textMedium,
                  ),
                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      final idx = DummyData.exitTickets.indexOf(ticket);
                      if (idx != -1) {
                        DummyData.exitTickets[idx] = ExitTicketModel(
                          id: ticket.id, title: ticket.title, status: 'Active',
                          joinCode: code, questions: ticket.questions,
                          responses: ticket.responses, attendance: ticket.attendance,
                          trackAttendance: ticket.trackAttendance, date: ticket.date,
                        );
                      }
                    });
                    _showLaunchSuccess(code);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: AppTheme.primary,
                  ),
                  child: const Text('Launch', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showLaunchSuccess(String code) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 60, height: 60,
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.receipt_long_rounded, color: AppTheme.primary, size: 28)),
          const SizedBox(height: 14),
          const Text('Exit Ticket Launched!', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
          const SizedBox(height: 6),
          const Text('Share this join code with your students', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
          const SizedBox(height: 14),
          const Text('Join Code', style: TextStyle(fontSize: 11, color: AppTheme.textLight)),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(code, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.primary, letterSpacing: 5)),
            const SizedBox(width: 10),
            IconButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: code));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied!'), behavior: SnackBarBehavior.floating));
              },
              icon: const Icon(Icons.copy_rounded, color: AppTheme.primary),
              style: IconButton.styleFrom(backgroundColor: AppTheme.primary.withOpacity(0.1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            ),
          ]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700)),
          )),
        ])),
      ),
    );
  }

  String _genCode() {
    const c = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final t = DateTime.now().millisecondsSinceEpoch;
    return List.generate(6, (i) => c[(t ~/ (i + 1)) % c.length]).join();
  }

  void _endTicket(ExitTicketModel ticket) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.warning.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.stop_circle_outlined, color: AppTheme.warning, size: 28),
            ),
            const SizedBox(height: 14),
            const Text('End Exit Ticket?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
            const SizedBox(height: 8),
            const Text('This will stop accepting new responses. The ticket will be moved to Ended.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: AppTheme.divider),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    foregroundColor: AppTheme.textMedium,
                  ),
                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      final idx = DummyData.exitTickets.indexOf(ticket);
                      if (idx != -1) {
                        DummyData.exitTickets[idx] = ExitTicketModel(
                          id: ticket.id, title: ticket.title, status: 'Ended',
                          joinCode: ticket.joinCode, questions: ticket.questions,
                          responses: ticket.responses, attendance: ticket.attendance,
                          trackAttendance: ticket.trackAttendance, date: ticket.date,
                        );
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Exit ticket ended'), behavior: SnackBarBehavior.floating),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: AppTheme.warning,
                  ),
                  child: const Text('End Ticket', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _confirmArchive(ExitTicketModel ticket) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.warning_amber_rounded, color: AppTheme.primary, size: 28),
            ),
            const SizedBox(height: 14),
            const Text('Confirm Action', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
            const SizedBox(height: 8),
            const Text(
              'Are you sure you want to archive this exit ticket? It will be moved to the Archived section and can be deleted later.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: AppTheme.divider),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    foregroundColor: AppTheme.textMedium,
                  ),
                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      final idx = DummyData.exitTickets.indexOf(ticket);
                      if (idx != -1) {
                        DummyData.exitTickets[idx] = ExitTicketModel(
                          id: ticket.id, title: ticket.title, status: 'Archived',
                          joinCode: ticket.joinCode, questions: ticket.questions,
                          responses: ticket.responses, attendance: ticket.attendance,
                          trackAttendance: ticket.trackAttendance, date: ticket.date,
                        );
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ticket archived'), behavior: SnackBarBehavior.floating),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: AppTheme.primary,
                  ),
                  child: const Text('Confirm', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _confirmDelete(ExitTicketModel ticket) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.delete_forever_rounded, color: AppTheme.error, size: 28),
            ),
            const SizedBox(height: 14),
            const Text('Delete Permanently?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
            const SizedBox(height: 8),
            const Text(
              'This action cannot be undone. The exit ticket and all its data will be permanently deleted.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: AppTheme.divider),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    foregroundColor: AppTheme.textMedium,
                  ),
                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      DummyData.exitTickets.remove(ticket);
                      if (_list.isEmpty && _filter != 'All') _filter = 'All';
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ticket permanently deleted'), backgroundColor: AppTheme.error, behavior: SnackBarBehavior.floating),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: AppTheme.error,
                  ),
                  child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _empty() => Padding(
    padding: const EdgeInsets.all(40),
    child: Center(child: Column(children: [
      Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
      const SizedBox(height: 14),
      Text('No exit tickets', style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
      const SizedBox(height: 6),
      Text('Create your first exit ticket to start collecting student feedback',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
      const SizedBox(height: 18),
      ElevatedButton.icon(
        onPressed: _goCreate,
        icon: const Icon(Icons.add_rounded, size: 14),
        label: const Text('Create Exit Ticket'),
      ),
    ])),
  );

  void _goCreate() async {
    final ok = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateExitTicketFlow()));
    if (ok == true) setState(() {});
  }
}

// ══════════════════════════════════════════════════════════
// 2.  CREATE FLOW  (3 Steps)
// ══════════════════════════════════════════════════════════
class CreateExitTicketFlow extends StatefulWidget {
  const CreateExitTicketFlow({super.key});
  @override
  State<CreateExitTicketFlow> createState() => _CreateExitTicketFlowState();
}

class _CreateExitTicketFlowState extends State<CreateExitTicketFlow> {
  int _step = 1;
  final _titleCtrl = TextEditingController();
  bool _attendance = true;
  List<ExitTicketQuestion> _questions = [ExitTicketQuestion(prompt: '', type: 'Short Text')];
  // MCQ options controllers per question (parallel list)
  List<List<TextEditingController>> _mcqCtrls = [[]];
  String _code = '';

  @override
  void dispose() {
    _titleCtrl.dispose();
    for (final row in _mcqCtrls) { for (final c in row) c.dispose(); }
    super.dispose();
  }

  bool get _s1ok => _titleCtrl.text.trim().isNotEmpty;
  bool get _s2ok => _questions.every((q) => q.prompt.trim().isNotEmpty);

  void _next() {
    if (_step == 1 && !_s1ok) { _snack('Please enter a title'); return; }
    if (_step == 2 && !_s2ok) { _snack('Fill all question prompts'); return; }
    if (_step < 3) setState(() => _step++);
  }

  void _back() { if (_step > 1) setState(() => _step--); }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppTheme.error, behavior: SnackBarBehavior.floating));

  String _genCode() {
    const c = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final t = DateTime.now().millisecondsSinceEpoch;
    return List.generate(6, (i) => c[(t ~/ (i + 1)) % c.length]).join();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface, elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Create Exit Ticket',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
      ),
      body: Column(children: [
        _StepBar(step: _step),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: _step == 1 ? _step1() : _step == 2 ? _step2() : _step3(),
        )),
      ]),
    );
  }

  // ─ STEP 1 ────────────────────────────────────────────────
  Widget _step1() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Exit Ticket Title',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
    const SizedBox(height: 10),
    TextField(
      controller: _titleCtrl,
      autofocus: true,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(fontSize: 15, color: AppTheme.textDark),
      decoration: InputDecoration(
        hintText: 'e.g., End of Class Feedback',
        hintStyle: const TextStyle(color: AppTheme.textLight),
        filled: true, fillColor: AppTheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _s1ok ? AppTheme.primary : AppTheme.divider, width: _s1ok ? 2 : 1)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _s1ok ? AppTheme.primary : AppTheme.divider, width: _s1ok ? 2 : 1)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    ),
    const SizedBox(height: 18),
    Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.divider)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 22, height: 22,
          child: Checkbox(
            value: _attendance,
            onChanged: (v) => setState(() => _attendance = v!),
            activeColor: AppTheme.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Mark attendance when students submit',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
          SizedBox(height: 2),
          Text('Automatically track which students attended based on submission',
              style: TextStyle(fontSize: 11, color: AppTheme.textLight, height: 1.4)),
        ])),
      ]),
    ),
    const SizedBox(height: 30),
    Row(children: [
      Expanded(
        child: OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: AppTheme.divider), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              foregroundColor: AppTheme.textMedium),
          child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(flex: 2, child: ElevatedButton(
        onPressed: _s1ok ? _next : null,
        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Continue', style: TextStyle(fontWeight: FontWeight.w700)),
          SizedBox(width: 6),
          Icon(Icons.arrow_forward_rounded, size: 15),
        ]),
      )),
    ]),
  ]);

  // ─ STEP 2 ────────────────────────────────────────────────
  Widget _step2() {
    const types = ['Short Text', 'Multiple Choice', 'Likert Scale', 'True / False'];
    const likertLabels = [
      '1. Strongly Agree',
      '2. Agree',
      '3. Neutral',
      '4. Disagree',
      '5. Strongly Disagree',
    ];
    return Column(children: [
      ...List.generate(_questions.length, (i) {
        final q = _questions[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.divider)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Question ${i + 1}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textDark))),
              if (_questions.length > 1)
                IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppTheme.error, size: 18),
                    onPressed: () => setState(() {
                      _questions.removeAt(i);
                      for (final c in _mcqCtrls[i]) c.dispose();
                      _mcqCtrls.removeAt(i);
                    }),
                    padding: EdgeInsets.zero, constraints: const BoxConstraints()),
            ]),
            const SizedBox(height: 10),
            const Text('Question Prompt', style: TextStyle(fontSize: 11, color: AppTheme.textMedium, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: TextEditingController(text: q.prompt)..selection = TextSelection.collapsed(offset: q.prompt.length),
              onChanged: (v) => setState(() => _questions[i] = q.copyWith(prompt: v)),
              maxLines: 2,
              style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
              decoration: InputDecoration(
                hintText: "What would you like to ask?",
                hintStyle: const TextStyle(color: AppTheme.textLight, fontSize: 12),
                filled: true, fillColor: AppTheme.background,
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Question Type', style: TextStyle(fontSize: 11, color: AppTheme.textMedium, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.divider)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: q.type, isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  borderRadius: BorderRadius.circular(10),
                  style: const TextStyle(fontSize: 13, color: AppTheme.textDark, fontFamily: 'Poppins'),
                  items: types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    // When switching away from MCQ, dispose old controllers
                    if (v != 'Multiple Choice') {
                      for (final c in _mcqCtrls[i]) c.dispose();
                      _mcqCtrls[i] = [];
                    }
                    setState(() => _questions[i] = q.copyWith(type: v));
                  },
                ),
              ),
            ),
            // ── Multiple Choice: dynamic editable options ──
            if (q.type == 'Multiple Choice') ...[
              const SizedBox(height: 12),
              const Text('Answer Options', style: TextStyle(fontSize: 11, color: AppTheme.textMedium, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              // Existing options
              ...List.generate(_mcqCtrls[i].length, (j) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Container(
                      width: 26, height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.divider),
                        color: AppTheme.background,
                      ),
                      child: Center(child: Text(
                        String.fromCharCode(65 + j), // A, B, C...
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMedium),
                      )),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _mcqCtrls[i][j],
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
                        decoration: InputDecoration(
                          hintText: 'Option ${String.fromCharCode(65 + j)}',
                          hintStyle: const TextStyle(color: AppTheme.textLight, fontSize: 12),
                          filled: true, fillColor: AppTheme.background,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.divider)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.divider)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
                        ),
                      ),
                    ),
                    if (_mcqCtrls[i].length > 1) ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => setState(() {
                          _mcqCtrls[i][j].dispose();
                          _mcqCtrls[i].removeAt(j);
                        }),
                        child: const Icon(Icons.close_rounded, size: 16, color: AppTheme.error),
                      ),
                    ],
                  ]),
                );
              }),
              // Add Option button
              if (_mcqCtrls[i].length < 6)
                GestureDetector(
                  onTap: () => setState(() => _mcqCtrls[i].add(TextEditingController())),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.add_rounded, color: AppTheme.primary, size: 16),
                      SizedBox(width: 4),
                      Text('Add Option', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                    ]),
                  ),
                ),
            ],
            if (q.type == 'True / False') ...[
              const SizedBox(height: 10),
              Row(children: [
                _tfChip('True', Icons.check_rounded, AppTheme.success),
                const SizedBox(width: 8),
                _tfChip('False', Icons.close_rounded, AppTheme.error),
              ]),
            ],
            if (q.type == 'Likert Scale') ...[
              const SizedBox(height: 12),
              const Text('Likert Scale Options', style: TextStyle(fontSize: 11, color: AppTheme.textMedium, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: likertLabels.map((label) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textDark)),
                  )).toList(),
                ),
              ),
            ],
          ]),
        );
      }),

      GestureDetector(
        onTap: () => setState(() {
          _questions.add(ExitTicketQuestion(prompt: '', type: 'Short Text'));
          _mcqCtrls.add([]);
        }),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.divider)),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add_rounded, color: AppTheme.primary, size: 18),
            SizedBox(width: 6),
            Text('Add Question', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ),
      ),
      const SizedBox(height: 24),
      Row(children: [
        OutlinedButton(
          onPressed: _back,
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              side: const BorderSide(color: AppTheme.divider), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              foregroundColor: AppTheme.textMedium),
          child: const Text('Back', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 12),
        Expanded(child: ElevatedButton(
          onPressed: _s2ok ? _next : null,
          child: const Text('Continue', style: TextStyle(fontWeight: FontWeight.w700)),
        )),
      ]),
      const SizedBox(height: 20),
    ]);
  }

  Widget _tfChip(String label, IconData ic, Color c) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 7),
    decoration: BoxDecoration(color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(8), border: Border.all(color: c.withOpacity(0.3))),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(ic, color: c, size: 13), const SizedBox(width: 4),
      Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
    ]),
  ));

  // ─ STEP 3 ────────────────────────────────────────────────
  Widget _step3() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.divider)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Review Exit Ticket', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
        const SizedBox(height: 14),
        _rv('Title', _titleCtrl.text.trim()),
        const SizedBox(height: 10),
        Text('Questions (${_questions.length})', style: const TextStyle(fontSize: 12, color: AppTheme.textMedium, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        ..._questions.asMap().entries.map((e) => Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(8)),
          child: Row(children: [
            SizedBox(width: 90, child: Text('Q${e.key+1}: ${e.value.type}', style: const TextStyle(fontSize: 11, color: AppTheme.textMedium))),
            Expanded(child: Text(e.value.prompt, style: const TextStyle(fontSize: 11, color: AppTheme.textDark), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
        )),
        const SizedBox(height: 8),
        _rv('Settings', _attendance ? 'Attendance tracking enabled' : 'No attendance tracking'),
      ]),
    ),
    const SizedBox(height: 20),
    Row(children: [
      OutlinedButton(
        onPressed: _back,
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            side: const BorderSide(color: AppTheme.divider), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            foregroundColor: AppTheme.textMedium),
        child: const Text('Back to Edit', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
      ),
      const Spacer(),
      OutlinedButton(
        onPressed: () {
          DummyData.exitTickets.insert(0, ExitTicketModel(
            id: 'et_${DateTime.now().millisecondsSinceEpoch}',
            title: _titleCtrl.text.trim(),
            status: 'Draft', joinCode: '----',
            questions: _buildQuestionsWithOptions(),
            responses: 0, attendance: 0, trackAttendance: _attendance,
            date: 'Apr 22, 2026',
          ));
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved as draft'), behavior: SnackBarBehavior.floating));
          Navigator.pop(context, true);
        },
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            side: const BorderSide(color: AppTheme.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            foregroundColor: AppTheme.primary),
        child: const Text('Save as Draft', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
      ),
      const SizedBox(width: 8),
      ElevatedButton.icon(
        onPressed: _launch,
        icon: const Icon(Icons.rocket_launch_rounded, size: 14),
        label: const Text('Launch Exit Ticket', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13)),
      ),
    ]),
  ]);

  Widget _rv(String k, String v) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 70, child: Text(k, style: const TextStyle(fontSize: 11, color: AppTheme.textLight))),
      Expanded(child: Text(v, style: const TextStyle(fontSize: 11, color: AppTheme.textDark, fontWeight: FontWeight.w600))),
    ]),
  );

  /// Builds questions list with MCQ options baked in from _mcqCtrls
  List<ExitTicketQuestion> _buildQuestionsWithOptions() {
    return List.generate(_questions.length, (i) {
      final q = _questions[i];
      if (q.type == 'Multiple Choice') {
        final opts = _mcqCtrls[i]
            .map((c) => c.text.trim())
            .where((t) => t.isNotEmpty)
            .toList();
        return q.copyWith(options: opts.isNotEmpty ? opts : null);
      }
      return q;
    });
  }

  void _launch() {
    final code = _genCode();
    _code = code;
    DummyData.exitTickets.insert(0, ExitTicketModel(
      id: 'et_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      status: 'Active', joinCode: code,
      questions: _buildQuestionsWithOptions(),
      responses: 0, attendance: 0, trackAttendance: _attendance,
      date: 'Apr 22, 2026',
    ));
    _showSuccess(code);
  }

  void _showSuccess(String code) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Row(children: [Icon(Icons.check_circle_rounded, color: Colors.white, size: 14), SizedBox(width: 8), Text('Exit ticket launched successfully!')]),
        backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating));

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 60, height: 60,
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.receipt_long_rounded, color: AppTheme.primary, size: 28)),
          const SizedBox(height: 14),
          const Text('Exit Ticket Launched!', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
          const SizedBox(height: 6),
          const Text('Share this join code with your students', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
          const SizedBox(height: 14),
          const Text('Join Code', style: TextStyle(fontSize: 11, color: AppTheme.textLight)),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(code, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.primary, letterSpacing: 5)),
            const SizedBox(width: 10),
            IconButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: code));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied!'), behavior: SnackBarBehavior.floating));
              },
              icon: const Icon(Icons.copy_rounded, color: AppTheme.primary),
              style: IconButton.styleFrom(backgroundColor: AppTheme.primary.withOpacity(0.1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            ),
          ]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context, true); },
            child: const Text('Go to Exit Ticket Library', style: TextStyle(fontWeight: FontWeight.w700)),
          )),
        ])),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// STEP BAR WIDGET
// ──────────────────────────────────────────────────────────
class _StepBar extends StatelessWidget {
  final int step;
  const _StepBar({required this.step});
  @override
  Widget build(BuildContext context) {
    const labels = ['Enter Title', 'Add Questions', 'Review & Launch'];
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(children: [
        Row(children: List.generate(3, (i) {
          final s = i + 1;
          final done = s < step;
          final active = s == step;
          return Expanded(child: Row(children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (done || active) ? AppTheme.primary : Colors.grey.shade200,
              ),
              child: Center(child: done
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                  : Text('$s', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                  color: active ? Colors.white : Colors.grey.shade500))),
            ),
            if (i < 2) Expanded(child: Container(height: 2, color: s < step ? AppTheme.primary : Colors.grey.shade200)),
          ]));
        })),
        const SizedBox(height: 8),
        Align(alignment: Alignment.centerLeft,
            child: Text('Step $step: ${labels[step - 1]}',
                style: const TextStyle(fontSize: 12, color: AppTheme.textMedium, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════
// 3.  STUDENT EXIT TICKET FORM
// ══════════════════════════════════════════════════════════
class StudentExitTicketForm extends StatefulWidget {
  final ExitTicketModel ticket;
  final String studentName;
  const StudentExitTicketForm({super.key, required this.ticket, required this.studentName});
  @override
  State<StudentExitTicketForm> createState() => _StudentExitTicketFormState();
}

class _StudentExitTicketFormState extends State<StudentExitTicketForm> {
  late List<TextEditingController> _ctrls;
  late List<int?> _likertValues;
  late List<bool?> _tfValues;
  late List<int?> _mcqSelected; // tracks selected option index per question
  bool _submitted = false;
  bool _loading = false;

  static const _likertLabels = [
    'Strongly Agree',
    'Agree',
    'Neutral',
    'Disagree',
    'Strongly Disagree',
  ];

  @override
  void initState() {
    super.initState();
    _ctrls = List.generate(widget.ticket.questions.length, (_) => TextEditingController());
    _likertValues = List.filled(widget.ticket.questions.length, null);
    _tfValues = List.filled(widget.ticket.questions.length, null);
    _mcqSelected = List.filled(widget.ticket.questions.length, null);
  }

  @override
  void dispose() {
    for (final c in _ctrls) c.dispose();
    super.dispose();
  }

  bool get _allAnswered {
    for (int i = 0; i < widget.ticket.questions.length; i++) {
      final q = widget.ticket.questions[i];
      if (q.type == 'Short Text' && _ctrls[i].text.trim().isEmpty) return false;
      if (q.type == 'Multiple Choice' && _mcqSelected[i] == null) return false;
      if (q.type == 'Likert Scale' && _likertValues[i] == null) return false;
      if (q.type == 'True / False' && _tfValues[i] == null) return false;
    }
    return true;
  }

  Future<void> _submit() async {
    if (!_allAnswered) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please answer all questions'), backgroundColor: AppTheme.error, behavior: SnackBarBehavior.floating));
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() { _loading = false; _submitted = true; });
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) return _successPage();
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.divider)),
            child: Row(children: [
              const Icon(Icons.person_outline_rounded, size: 16, color: AppTheme.textLight),
              const SizedBox(width: 8),
              const Text('Your Name', style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
              const Spacer(),
              Text(widget.studentName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
            ]),
          ),
          const SizedBox(height: 16),
          Text(widget.ticket.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
          const SizedBox(height: 4),
          Text('${widget.ticket.questions.length} questions • Anonymous response',
              style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
          const SizedBox(height: 18),

          ...List.generate(widget.ticket.questions.length, (i) {
            final q = widget.ticket.questions[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.divider)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 24, height: 24,
                    decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
                    child: Center(child: Text('${i+1}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary))),
                  ),
                  const SizedBox(width: 8),
                  Text('Question ${i+1}', style: const TextStyle(fontSize: 12, color: AppTheme.textMedium, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 10),
                Text(q.prompt, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark, height: 1.4)),
                const SizedBox(height: 12),

                if (q.type == 'Short Text') ...[
                  TextField(
                    controller: _ctrls[i],
                    onChanged: (_) => setState(() {}),
                    maxLines: 3,
                    maxLength: 500,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
                    decoration: InputDecoration(
                      hintText: 'Enter your response here...',
                      hintStyle: const TextStyle(color: AppTheme.textLight, fontSize: 12),
                      filled: true, fillColor: AppTheme.background,
                      contentPadding: const EdgeInsets.all(12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
                    ),
                  ),
                ],

                if (q.type == 'Multiple Choice') ...[
                  // Use actual options saved on the question; fall back to A/B/C/D labels if empty
                  Builder(builder: (_) {
                    final opts = (q.options != null && q.options!.isNotEmpty)
                        ? q.options!
                        : ['Option A', 'Option B', 'Option C', 'Option D'];
                    return Column(
                      children: List.generate(opts.length, (j) {
                        final selected = _mcqSelected[i] == j;
                        return GestureDetector(
                          onTap: () => setState(() => _mcqSelected[i] = j),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: selected ? AppTheme.primary.withOpacity(0.08) : AppTheme.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected ? AppTheme.primary : AppTheme.divider,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Row(children: [
                              Container(
                                width: 22, height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: selected ? AppTheme.primary : Colors.transparent,
                                  border: Border.all(
                                    color: selected ? AppTheme.primary : AppTheme.textLight,
                                    width: 2,
                                  ),
                                ),
                                child: selected
                                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(
                                opts[j],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                  color: selected ? AppTheme.primary : AppTheme.textDark,
                                ),
                              )),
                            ]),
                          ),
                        );
                      }),
                    );
                  }),
                ],

                if (q.type == 'True / False') ...[
                  Row(children: [
                    _tfOption(i, true),
                    const SizedBox(width: 10),
                    _tfOption(i, false),
                  ]),
                ],

                if (q.type == 'Likert Scale') ...[
                  const SizedBox(height: 4),
                  Column(
                    children: List.generate(5, (s) {
                      final selected = _likertValues[i] == s + 1;
                      return GestureDetector(
                        onTap: () => setState(() => _likertValues[i] = s + 1),
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected ? AppTheme.primary : AppTheme.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected ? AppTheme.primary : AppTheme.divider,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Row(children: [
                            Container(
                              width: 22, height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: selected ? Colors.white.withOpacity(0.25) : AppTheme.divider,
                              ),
                              child: Center(child: Text('${s+1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: selected ? Colors.white : AppTheme.textMedium,
                                ),
                              )),
                            ),
                            const SizedBox(width: 12),
                            Text(_likertLabels[s],
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? Colors.white : AppTheme.textDark,
                              ),
                            ),
                          ]),
                        ),
                      );
                    }),
                  ),
                ],
              ]),
            );
          }),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _submit,
              icon: _loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(_loading ? 'Submitting...' : 'Submit Response',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 28),
        ]),
      )),
    );
  }

  Widget _tfOption(int qi, bool isTrue) {
    final selected = _tfValues[qi] == isTrue;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _tfValues[qi] = isTrue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? (isTrue ? AppTheme.success.withOpacity(0.12) : AppTheme.error.withOpacity(0.12)) : AppTheme.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? (isTrue ? AppTheme.success : AppTheme.error) : AppTheme.divider, width: selected ? 2 : 1),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(isTrue ? Icons.check_rounded : Icons.close_rounded, size: 16, color: selected ? (isTrue ? AppTheme.success : AppTheme.error) : AppTheme.textLight),
          const SizedBox(width: 6),
          Text(isTrue ? 'True' : 'False', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: selected ? (isTrue ? AppTheme.success : AppTheme.error) : AppTheme.textMedium)),
        ]),
      ),
    ));
  }

  Widget _successPage() => Scaffold(
    backgroundColor: AppTheme.background,
    body: Center(child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(color: AppTheme.success.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: AppTheme.success, width: 3)),
          child: const Icon(Icons.check_rounded, color: AppTheme.success, size: 44),
        ),
        const SizedBox(height: 22),
        const Text('Response Submitted!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
        const SizedBox(height: 8),
        const Text('Your feedback has been recorded anonymously. Thank you!',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppTheme.textMedium, height: 1.5)),
        const SizedBox(height: 30),
        SizedBox(width: double.infinity, height: 50,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            icon: const Icon(Icons.home_rounded, size: 18),
            label: const Text('Back to Home', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    )),
  );
}
