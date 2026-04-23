import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';
import '../models/dummy_data.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _selectedFilter = 'All';
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  final List<String> _filters = ['All', 'Ready', 'Active', 'Finished'];

  List get _filteredQuizzes {
    return DummyData.quizzes.where((q) {
      final matchesFilter = _selectedFilter == 'All' || q.status == _selectedFilter;
      final matchesSearch = _searchQuery.isEmpty || q.title.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
  }

  void _deleteQuiz(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Quiz'),
        content: const Text('Are you sure you want to delete this quiz? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Quiz deleted successfully'), backgroundColor: AppTheme.success),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showLaunchModal(BuildContext context, dynamic quiz) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LibraryLaunchModal(quizTitle: quiz.title),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: FeedEchoAppBar(
        title: 'Quiz Library',
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppTheme.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.createQuiz),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search + Filter
          Container(
            color: AppTheme.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                // Search
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(fontSize: 14, fontFamily: 'Poppins'),
                  decoration: InputDecoration(
                    hintText: 'Search quizzes...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textLight),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear_rounded, color: AppTheme.textLight),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.divider)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.divider)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
                    filled: true,
                    fillColor: AppTheme.background,
                  ),
                ),
                const SizedBox(height: 12),

                // Filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((f) {
                      final selected = _selectedFilter == f;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedFilter = f),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected ? AppTheme.primary : AppTheme.background,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: selected ? AppTheme.primary : AppTheme.divider),
                          ),
                          child: Text(
                            f,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : AppTheme.textMedium,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 8),

                // Stats row
                Row(
                  children: [
                    _statDot(Colors.grey, 'Total: ${DummyData.quizzes.length}'),
                    const SizedBox(width: 12),
                    _statDot(AppTheme.success, 'Ready: ${DummyData.quizzes.where((q) => q.status == 'Ready').length}'),
                    const SizedBox(width: 12),
                    _statDot(Colors.blue, 'Active: ${DummyData.quizzes.where((q) => q.status == 'Active').length}'),
                    const SizedBox(width: 12),
                    _statDot(AppTheme.primary, 'Finished: ${DummyData.quizzes.where((q) => q.status == 'Finished').length}'),
                  ],
                ),
              ],
            ),
          ),

          Divider(height: 1, color: AppTheme.divider),

          // Quiz List
          Expanded(
            child: _filteredQuizzes.isEmpty
                ? EmptyState(
              icon: Icons.library_books_outlined,
              title: 'No quizzes found',
              subtitle: 'Create your first quiz to get started',
              buttonText: 'Create Quiz',
              onButtonTap: () => Navigator.pushNamed(context, AppRoutes.createQuiz),
            )
                : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _filteredQuizzes.length,
              itemBuilder: (context, index) {
                final quiz = _filteredQuizzes[index];
                return _QuizCard(
                  quiz: quiz,
                  onLaunch: () => _showLaunchModal(context, quiz),
                  onEdit: () => Navigator.pushNamed(
                    context,
                    AppRoutes.quizBuilder,
                    arguments: {'quiz': quiz, 'editMode': true},
                  ),
                  onDelete: () => _deleteQuiz(quiz.id),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.createQuiz),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Quiz', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _statDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
      ],
    );
  }
}

// ─── Launch Bottom Sheet Modal ────────────────────────────────────────────────
class _LibraryLaunchModal extends StatefulWidget {
  final String quizTitle;
  const _LibraryLaunchModal({required this.quizTitle});

  @override
  State<_LibraryLaunchModal> createState() => _LibraryLaunchModalState();
}

class _LibraryLaunchModalState extends State<_LibraryLaunchModal> {
  String _selectedDelivery = 'instant';
  bool _requireNames = true;
  bool _shuffleQuestions = false;
  bool _shuffleAnswers = false;
  bool _showFeedback = true;
  bool _showFinalScore = true;
  bool _allowAnonymous = false;
  bool _isLaunching = false;

  final _liveDurationCtrl = TextEditingController(text: '30');
  final _studentTimeCtrl = TextEditingController(text: '15');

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

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = DateTime.now().millisecondsSinceEpoch;
    return List.generate(6, (i) => chars[(rand ~/ (i + 1)) % chars.length]).join();
  }

  void _launch() async {
    setState(() => _isLaunching = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    final code = _generateCode();
    final deliveryLabel = _deliveryMethods
        .firstWhere((m) => m['id'] == _selectedDelivery)['title'] as String;

    Navigator.pop(context); // close bottom sheet

    // Show access code dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AccessCodeDialog(
        quizTitle: widget.quizTitle,
        code: code,
        deliveryLabel: deliveryLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: screenHeight * 0.92,
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.divider,
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
            child: Row(
              children: [
                const Text(
                  'Launch Quiz',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                    fontFamily: 'Poppins',
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppTheme.textMedium, size: 22),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          Divider(color: AppTheme.divider, height: 1),

          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quiz name chip
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.quiz_rounded, color: AppTheme.primary, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.quizTitle,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Delivery Method
                  const Text('Delivery Method',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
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
                          color: selected
                              ? AppTheme.primary.withOpacity(0.08)
                              : AppTheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: selected ? AppTheme.primary : AppTheme.divider,
                              width: selected ? 2 : 1),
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
                              child: Icon(method['icon'] as IconData,
                                  color: selected ? Colors.white : AppTheme.textLight,
                                  size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(method['title'] as String,
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? AppTheme.primary
                                              : AppTheme.textDark)),
                                  const SizedBox(height: 2),
                                  Text(method['subtitle'] as String,
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textLight)),
                                ],
                              ),
                            ),
                            if (selected)
                              const Icon(Icons.check_circle_rounded,
                                  color: AppTheme.primary, size: 20),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  // Settings
                  const Text('Quiz Settings',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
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
                                  const Text('Quiz live for (minutes)',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textMedium)),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: _liveDurationCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: 'e.g. 30',
                                      border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: AppTheme.divider)),
                                      enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: AppTheme.divider)),
                                      focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: AppTheme.primary)),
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
                                  const Text('Each student gets (minutes)',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textMedium)),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: _studentTimeCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: 'e.g. 15',
                                      border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: AppTheme.divider)),
                                      enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: AppTheme.divider)),
                                      focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: AppTheme.primary)),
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
                        _ModalToggle(label: 'Require student names', value: _requireNames, onChanged: (v) => setState(() => _requireNames = v)),
                        _ModalToggle(label: 'Shuffle questions', value: _shuffleQuestions, onChanged: (v) => setState(() => _shuffleQuestions = v)),
                        _ModalToggle(label: 'Shuffle answers', value: _shuffleAnswers, onChanged: (v) => setState(() => _shuffleAnswers = v)),
                        _ModalToggle(label: 'Show question feedback', value: _showFeedback, onChanged: (v) => setState(() => _showFeedback = v)),
                        _ModalToggle(label: 'Show final score', value: _showFinalScore, onChanged: (v) => setState(() => _showFinalScore = v)),
                        _ModalToggle(label: 'Allow anonymous messages', value: _allowAnonymous, onChanged: (v) => setState(() => _allowAnonymous = v)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Bottom buttons
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border(top: BorderSide(color: AppTheme.divider)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _isLaunching ? null : _launch,
                    icon: _isLaunching
                        ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.rocket_launch_rounded, size: 18),
                    label: Text(_isLaunching ? 'Launching...' : 'Launch Quiz',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Access Code Dialog ───────────────────────────────────────────────────────
class _AccessCodeDialog extends StatefulWidget {
  final String quizTitle;
  final String code;
  final String deliveryLabel;

  const _AccessCodeDialog({
    required this.quizTitle,
    required this.code,
    required this.deliveryLabel,
  });

  @override
  State<_AccessCodeDialog> createState() => _AccessCodeDialogState();
}

class _AccessCodeDialogState extends State<_AccessCodeDialog> {
  bool _copied = false;

  void _copyCode() {
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Code copied to clipboard!',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Checkmark circle
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 34),
            ),

            const SizedBox(height: 16),

            const Text(
              'Quiz Launched',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                  fontFamily: 'Poppins'),
            ),

            const SizedBox(height: 6),

            const Text(
              'Share this code with students',
              style: TextStyle(fontSize: 13, color: AppTheme.textMedium),
            ),

            const SizedBox(height: 20),

            // Access code box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.divider, width: 1.5),
              ),
              child: Column(
                children: [
                  const Text(
                    'Student Access Code',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.code,
                    style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 6,
                        color: AppTheme.textDark,
                        fontFamily: 'Poppins'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Copy Code button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _copyCode,
                icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded, size: 18),
                label: Text(
                    _copied ? 'Copied!' : 'Copy Code',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                        fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _copied ? AppTheme.success : AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Close button
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMedium),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Toggle row widget ────────────────────────────────────────────────────────
class _ModalToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ModalToggle({required this.label, required this.value, required this.onChanged});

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

// ─── Quiz Card ────────────────────────────────────────────────────────────────
class _QuizCard extends StatelessWidget {
  final dynamic quiz;
  final VoidCallback onLaunch;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _QuizCard({required this.quiz, required this.onLaunch, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  quiz.title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                ),
              ),
              StatusBadge(status: quiz.status),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              _tag(quiz.type, AppTheme.primary.withOpacity(0.08), AppTheme.primary),
              _tag('${quiz.questionCount} questions', AppTheme.background, AppTheme.textMedium),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 12, color: AppTheme.textLight),
              const SizedBox(width: 4),
              Text(quiz.date, style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
            ],
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: onLaunch,
            icon: const Icon(Icons.rocket_launch_rounded, size: 16),
            label: const Text('Launch Quiz'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 42),
              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 14),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    textStyle: const TextStyle(fontSize: 12, fontFamily: 'Poppins'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 14, color: AppTheme.error),
                  label: const Text('Delete', style: TextStyle(color: AppTheme.error)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    side: const BorderSide(color: AppTheme.error),
                    textStyle: const TextStyle(fontSize: 12, fontFamily: 'Poppins'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 11, color: fg, fontWeight: FontWeight.w500)),
    );
  }
}
