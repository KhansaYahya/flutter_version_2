import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';

class QuizLaunchedScreen extends StatefulWidget {
  final Map<String, dynamic> args;
  const QuizLaunchedScreen({super.key, required this.args});

  @override
  State<QuizLaunchedScreen> createState() => _QuizLaunchedScreenState();
}

class _QuizLaunchedScreenState extends State<QuizLaunchedScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  bool _copied = false;

  final String _accessCode = 'FE${(1000 + DateTime.now().millisecond % 9000).toString()}';

  String get _quizTitle => widget.args['quizTitle'] ?? 'Quiz';
  String get _delivery => widget.args['delivery'] ?? 'instant';

  String get _deliveryLabel {
    switch (_delivery) {
      case 'instant': return 'Instant Feedback';
      case 'open': return 'Open Navigation';
      case 'teacher': return 'Teacher Paced';
      default: return 'Instant Feedback';
    }
  }

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _scaleController.forward();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _accessCode));
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Code copied to clipboard!'),
          ],
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Success icon
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryDark]),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 20, spreadRadius: 4),
                    ],
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 46),
                ),
              ),

              const SizedBox(height: 24),

              const Text('Quiz Launched! 🎉', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textDark, fontFamily: 'Poppins')),
              const SizedBox(height: 8),
              Text(
                '"$_quizTitle" is now live in $_deliveryLabel mode',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppTheme.textLight, height: 1.5),
              ),

              const SizedBox(height: 32),

              // Access code box
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.divider),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    const Text('Student Access Code', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
                    const SizedBox(height: 14),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.divider),
                      ),
                      child: Text(
                        _accessCode,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: 6, fontFamily: 'Poppins'),
                      ),
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton.icon(
                      onPressed: _copyCode,
                      icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded, size: 16),
                      label: Text(_copied ? 'Copied!' : 'Copy Code'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: _copied ? AppTheme.success : AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Info chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _InfoChip(icon: Icons.timer_outlined, label: '30 min live'),
                  _InfoChip(icon: Icons.bolt_rounded, label: _deliveryLabel),
                  _InfoChip(icon: Icons.people_outline, label: '0 joined'),
                ],
              ),

              const SizedBox(height: 32),

              // How to join instructions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F7FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: Colors.blue, size: 18),
                        SizedBox(width: 8),
                        Text('How students join', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.blue)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _Step(number: '1', text: 'Open FeedEcho app or go to feedecho.com'),
                    _Step(number: '2', text: 'Tap "Join Session" and enter the access code'),
                    _Step(number: '3', text: 'Enter their name and start the quiz'),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: 'Back to Library',
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.library, (r) => r.settings.name == AppRoutes.home),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      text: 'View Results',
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.reports),
                      icon: Icons.bar_chart_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              TextButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (r) => false),
                child: const Text('Go to Dashboard', style: TextStyle(color: AppTheme.textLight, fontSize: 13)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMedium, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String number;
  final String text;

  const _Step({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            child: Center(child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.textMedium, height: 1.5))),
        ],
      ),
    );
  }
}
