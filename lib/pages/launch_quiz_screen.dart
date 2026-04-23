import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';

class LaunchQuizScreen extends StatefulWidget {
  final Map<String, dynamic> args;
  const LaunchQuizScreen({super.key, required this.args});

  @override
  State<LaunchQuizScreen> createState() => _LaunchQuizScreenState();
}

class _LaunchQuizScreenState extends State<LaunchQuizScreen> {
  String _selectedDelivery = 'instant';
  bool _requireNames = true;
  bool _shuffleQuestions = false;
  bool _shuffleAnswers = false;
  bool _showFeedback = true;
  bool _showFinalScore = true;
  bool _allowAnonymous = false;
  final _liveDurationCtrl = TextEditingController(text: '30');
  final _studentTimeCtrl = TextEditingController(text: '15');
  bool _isLaunching = false;

  String get _quizTitle => widget.args['quizTitle'] ?? widget.args['quiz']?.title ?? 'Quiz';

  final List<Map<String, dynamic>> _deliveryMethods = [
    {
      'id': 'instant',
      'title': 'Instant Feedback',
      'subtitle': 'Students see results immediately after each question',
      'icon': Icons.bolt_rounded,
    },
    {
      'id': 'open',
      'title': 'Open Navigation',
      'subtitle': 'Students can navigate between questions freely',
      'icon': Icons.people_outline_rounded,
    },
    {
      'id': 'teacher',
      'title': 'Teacher Paced',
      'subtitle': 'Teacher controls when students see each question',
      'icon': Icons.shield_outlined,
    },
  ];

  void _launch() async {
    setState(() => _isLaunching = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLaunching = false);
    if (mounted) {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.quizLaunched,
        arguments: {'quizTitle': _quizTitle, 'delivery': _selectedDelivery},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: const FeedEchoAppBar(title: 'Launch Quiz'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quiz name
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.quiz_rounded, color: AppTheme.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(_quizTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Delivery Method
            const Text('Delivery Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
            const SizedBox(height: 12),

            ..._deliveryMethods.map((method) {
              final selected = _selectedDelivery == method['id'];
              return GestureDetector(
                onTap: () => setState(() => _selectedDelivery = method['id']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primary.withOpacity(0.08) : AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: selected ? AppTheme.primary : AppTheme.divider, width: selected ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: selected ? AppTheme.primary : AppTheme.background,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(method['icon'] as IconData, color: selected ? Colors.white : AppTheme.textLight, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(method['title'] as String, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: selected ? AppTheme.primary : AppTheme.textDark)),
                            const SizedBox(height: 2),
                            Text(method['subtitle'] as String, style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                          ],
                        ),
                      ),
                      if (selected) const Icon(Icons.check_circle_rounded, color: AppTheme.primary, size: 20),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            // Quiz Settings
            const Text('Quiz Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Quiz live for (minutes)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _liveDurationCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'e.g. 30 minutes',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.primary)),
                                filled: true,
                                fillColor: AppTheme.background,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                hintStyle: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Each student gets (minutes)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _studentTimeCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'e.g. 15 minutes',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.primary)),
                                filled: true,
                                fillColor: AppTheme.background,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                hintStyle: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  Divider(color: AppTheme.divider),
                  const SizedBox(height: 4),

                  _ToggleSetting(label: 'Require student names', value: _requireNames, onChanged: (v) => setState(() => _requireNames = v)),
                  _ToggleSetting(label: 'Shuffle questions', value: _shuffleQuestions, onChanged: (v) => setState(() => _shuffleQuestions = v)),
                  _ToggleSetting(label: 'Shuffle answers', value: _shuffleAnswers, onChanged: (v) => setState(() => _shuffleAnswers = v)),
                  _ToggleSetting(label: 'Show question feedback', value: _showFeedback, onChanged: (v) => setState(() => _showFeedback = v)),
                  _ToggleSetting(label: 'Show final score', value: _showFinalScore, onChanged: (v) => setState(() => _showFinalScore = v)),
                  _ToggleSetting(label: 'Allow anonymous student messages', value: _allowAnonymous, onChanged: (v) => setState(() => _allowAnonymous = v)),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    text: 'Cancel',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    text: 'Launch Quiz',
                    onPressed: _launch,
                    isLoading: _isLaunching,
                    icon: Icons.rocket_launch_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ToggleSetting extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleSetting({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textDark)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}