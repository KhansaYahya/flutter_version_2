// lib/pages/student_join_screen.dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';
import '../models/dummy_data.dart';
import 'exit_ticket_screen.dart';

class StudentJoinScreen extends StatefulWidget {
  const StudentJoinScreen({super.key});
  @override
  State<StudentJoinScreen> createState() => _StudentJoinScreenState();
}

class _StudentJoinScreenState extends State<StudentJoinScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _isLoading = false;
  bool _codeVerified = false;
  String _sessionType = '';
  ExitTicketModel? _foundTicket;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please enter a valid session code'),
          backgroundColor: AppTheme.error, behavior: SnackBarBehavior.floating));
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));

    ExitTicketModel? foundET;
    try {
      foundET = DummyData.exitTickets.firstWhere(
              (t) => t.joinCode.toUpperCase() == code && t.status == 'Active');
    } catch (_) { foundET = null; }

    setState(() {
      _isLoading = false;
      _codeVerified = true;
      _foundTicket = foundET;
      _sessionType = foundET != null ? 'exit_ticket' : 'quiz';
    });
    _fadeCtrl.forward();
  }

  Future<void> _joinSession() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (_sessionType == 'exit_ticket' && _foundTicket != null) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => StudentExitTicketForm(
          ticket: _foundTicket!,
          studentName: _nameCtrl.text.trim(),
        ),
      ));
    } else {
      Navigator.pushNamed(context, AppRoutes.studentQuiz, arguments: {
        'name': _nameCtrl.text.trim(),
        'code': _codeCtrl.text.trim().toUpperCase(),
      });
    }
  }

  void _goBack() {
    // Safe navigation — go to login and clear stack
    Navigator.pushNamedAndRemoveUntil(
        context, AppRoutes.login, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _goBack();
        return false;
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Header gradient
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [AppTheme.primaryDark, AppTheme.primary],
                    ),
                  ),
                  child: Column(children: [
                    Row(children: [
                      GestureDetector(
                          onTap: _goBack,
                          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20)),
                      const Spacer(),
                      const Text('FeedEcho', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 24),
                    Container(
                      width: 74, height: 74,
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15), shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2)),
                      child: const Icon(Icons.people_rounded, color: Colors.white, size: 34),
                    ),
                    const SizedBox(height: 14),
                    const Text('Join Session',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(height: 8),
                    const Text(
                        'Enter your name and session code provided by\nyour teacher to join quiz or exit ticket',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.5)),
                  ]),
                ),

                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      const Text('Your Name',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        style: const TextStyle(fontSize: 15, color: AppTheme.textDark, fontFamily: 'Poppins'),
                        decoration: InputDecoration(
                          hintText: 'Enter your full name',
                          prefixIcon: const Icon(Icons.person_outline_rounded, color: AppTheme.textLight, size: 20),
                          filled: true, fillColor: AppTheme.surface,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.divider)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.divider)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Your name is required';
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      const Text('Session Code',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: TextFormField(
                            controller: _codeCtrl,
                            textCapitalization: TextCapitalization.characters,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 6, color: AppTheme.textDark, fontFamily: 'Poppins'),
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              hintText: 'e.g. E4B2RS',
                              hintStyle: const TextStyle(fontSize: 15, letterSpacing: 2, color: AppTheme.textLight, fontWeight: FontWeight.w400),
                              filled: true, fillColor: AppTheme.surface,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.divider)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.divider)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              suffixIcon: _codeVerified ? const Icon(Icons.check_circle_rounded, color: AppTheme.success) : null,
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Session code is required';
                              if (v.trim().length < 4) return 'Enter a valid code';
                              return null;
                            },
                            onChanged: (_) {
                              if (_codeVerified) { setState(() => _codeVerified = false); _fadeCtrl.reverse(); }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(height: 56,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _verifyCode,
                            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                            child: _isLoading && !_codeVerified
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text('Verify', style: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 4),
                      const Text('Enter the 6-character code provided by your teacher',
                          style: TextStyle(fontSize: 11, color: AppTheme.textLight)),

                      if (_codeVerified)
                        FadeTransition(
                          opacity: _fadeAnim,
                          child: Container(
                            margin: const EdgeInsets.only(top: 14),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: _sessionType == 'exit_ticket' ? const Color(0xFFF0FFF4) : AppTheme.primary.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: (_sessionType == 'exit_ticket' ? AppTheme.success : AppTheme.primary).withOpacity(0.3)),
                            ),
                            child: Row(children: [
                              Icon(Icons.check_circle_rounded,
                                  color: _sessionType == 'exit_ticket' ? AppTheme.success : AppTheme.primary, size: 20),
                              const SizedBox(width: 10),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Session Found! ✅',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                                        color: _sessionType == 'exit_ticket' ? AppTheme.success : AppTheme.primary)),
                                const SizedBox(height: 2),
                                Text(
                                    _sessionType == 'exit_ticket' && _foundTicket != null
                                        ? 'Exit Ticket: ${_foundTicket!.title}\nCode: ${_codeCtrl.text.trim().toUpperCase()}'
                                        : 'Quiz Session • Enter your name to join',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: (_sessionType == 'exit_ticket' ? AppTheme.success : AppTheme.primary).withOpacity(0.8),
                                        height: 1.4)),
                              ])),
                            ]),
                          ),
                        ),

                      const SizedBox(height: 28),

                      PrimaryButton(
                        text: _codeVerified
                            ? (_sessionType == 'exit_ticket' ? 'Open Exit Ticket' : 'Join Session')
                            : 'Verify Code First',
                        onPressed: _codeVerified ? _joinSession : null,
                        isLoading: _isLoading && _codeVerified,
                        icon: _sessionType == 'exit_ticket' ? Icons.receipt_long_rounded : Icons.arrow_forward_rounded,
                      ),

                      const SizedBox(height: 24),

                      GridView.count(
                        crossAxisCount: 2, shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 2.4,
                        children: [
                          _featureCard(Icons.timer_outlined, 'Timed Sessions', 'Complete within the set time'),
                          _featureCard(Icons.quiz_outlined, 'Interactive Quizzes', 'Multiple question types'),
                          _featureCard(Icons.bar_chart_rounded, 'Instant Feedback', 'Get results right away'),
                          _featureCard(Icons.receipt_long_outlined, 'Exit Tickets', 'Quick end-of-class check'),
                        ],
                      ),

                      const SizedBox(height: 20),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _featureCard(IconData ic, String title, String sub) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.divider)),
    child: Row(children: [
      Icon(ic, color: AppTheme.primary, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
        Text(sub, style: const TextStyle(fontSize: 9, color: AppTheme.textLight), maxLines: 1, overflow: TextOverflow.ellipsis),
      ])),
    ]),
  );
}
