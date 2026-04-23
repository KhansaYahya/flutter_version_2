import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../models/dummy_data.dart';

class QuizBuilderScreen extends StatefulWidget {
  final Map<String, dynamic> args;
  const QuizBuilderScreen({super.key, required this.args});

  @override
  State<QuizBuilderScreen> createState() => _QuizBuilderScreenState();
}

class _QuizBuilderScreenState extends State<QuizBuilderScreen> {
  final _titleCtrl = TextEditingController();
  final List<Map<String, dynamic>> _questions = [];
  bool _isSaved = false;
  bool _showTypeDropdown = false;

  String get _quizType => widget.args['type'] ?? 'mcq';
  bool get _isMixed => _quizType == 'mixed';

  String get _typeLabel {
    switch (_quizType) {
      case 'mcq':       return 'Multiple Choice Quiz';
      case 'truefalse': return 'True / False Quiz';
      case 'short':     return 'Short Answer Quiz';
      case 'long':      return 'Long Answer Quiz';
      default:          return 'Mixed Type Quiz';
    }
  }

  // Maps internal type key → display label for QuizModel
  String get _quizTypeDisplay {
    switch (_quizType) {
      case 'mcq':       return 'Multiple Choice';
      case 'truefalse': return 'True/False';
      case 'short':     return 'Short Answer';
      case 'long':      return 'Long Answer';
      default:          return 'Mixed';
    }
  }

  void _addQuestion([String? forcedType]) {
    final type = forcedType ?? _quizType;
    setState(() {
      _showTypeDropdown = false;
      _questions.add({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'question': '',
        'options': type == 'mcq'
            ? ['', '', '', '']
            : (type == 'truefalse' ? ['True', 'False'] : []),
        'correct': 0,
        'type': type,
      });
    });
  }

  void _toggleDropdown() {
    setState(() => _showTypeDropdown = !_showTypeDropdown);
  }

  void _removeQuestion(int index) {
    setState(() => _questions.removeAt(index));
  }

  void _saveQuiz() {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a quiz title'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one question'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // ── Build QuestionModel list from _questions ──────────────────────
    final List<QuestionModel> builtQuestions = _questions.map((q) {
      final opts = (q['options'] as List<dynamic>)
          .map((o) => o.toString())
          .toList();
      return QuestionModel(
        id: q['id'] as String,
        questionText: q['question'] as String,
        type: q['type'] as String,
        options: opts,
        correctOption: q['correct'] as int,
      );
    }).toList();

    // ── Insert into DummyData at top of list ──────────────────────────
    final newQuiz = QuizModel(
      id: 'q_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      type: _quizTypeDisplay,
      status: 'Ready',
      date: _formattedDate(),
      questionCount: _questions.length,
      questions: builtQuestions,
    );

    DummyData.quizzes.insert(0, newQuiz);

    setState(() => _isSaved = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Text('Quiz saved to library!',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
  }

  String _formattedDate() {
    final now = DateTime.now();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  void _showLaunchModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LaunchQuizModal(quizTitle: _titleCtrl.text),
    );
  }

  static const List<Map<String, dynamic>> _typeOptions = [
    {
      'type': 'mcq',
      'label': 'MCQs',
      'sub': 'Multiple Choice Questions',
      'icon': Icons.check_box_outlined,
      'color': Color(0xFF3B82F6),
    },
    {
      'type': 'truefalse',
      'label': 'True / False',
      'sub': 'True / False Questions',
      'icon': Icons.toggle_on_outlined,
      'color': Color(0xFF22C55E),
    },
    {
      'type': 'short',
      'label': 'Short Answer',
      'sub': 'Short Answer Questions',
      'icon': Icons.short_text_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'type': 'long',
      'label': 'Long Answer',
      'sub': 'Long Answer Questions',
      'icon': Icons.article_outlined,
      'color': Color(0xFFF97316),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_showTypeDropdown) setState(() => _showTypeDropdown = false);
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.surface,
          elevation: 0,
          leading: _isSaved
              ? TextButton.icon(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, '/library', (r) => r.settings.name == '/home'),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                size: 14, color: AppTheme.primary),
            label: const Text('Library',
                style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins')),
            style: TextButton.styleFrom(padding: const EdgeInsets.only(left: 8)),
          )
              : IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _typeLabel,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
                fontFamily: 'Poppins'),
          ),
          actions: [
            if (_isSaved)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TextButton.icon(
                  onPressed: () => _showLaunchModal(context),
                  icon: const Icon(Icons.rocket_launch_rounded,
                      size: 15, color: AppTheme.primary),
                  label: const Text('Launch',
                      style: TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Poppins',
                          fontSize: 13)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _isSaved
                  ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.success.withOpacity(0.4)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_rounded, size: 14, color: AppTheme.success),
                    SizedBox(width: 4),
                    Text('Saved',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.success,
                          fontFamily: 'Poppins',
                        )),
                  ],
                ),
              )
                  : TextButton.icon(
                onPressed: _saveQuiz,
                icon: const Icon(Icons.save_rounded, size: 15, color: AppTheme.primary),
                label: const Text('Save',
                    style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                        fontSize: 13)),
              ),
            ),
          ],
          bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 1, color: AppTheme.divider)),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Title card ─────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Quiz Title',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textMedium)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _titleCtrl,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                          color: AppTheme.textDark),
                      decoration: InputDecoration(
                        hintText: 'Enter your quiz title...',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.divider)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.divider)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
                        filled: true,
                        fillColor: AppTheme.background,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Text('Questions',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark)),
              const SizedBox(height: 12),

              // ── Empty state ────────────────────────────────────────────
              if (_questions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.quiz_outlined,
                            color: AppTheme.primary, size: 28),
                      ),
                      const SizedBox(height: 12),
                      const Text('No questions yet',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark)),
                      const SizedBox(height: 6),
                      Text(
                        'Click "Add Question" to start creating your $_typeLabel',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
                      ),
                      const SizedBox(height: 20),
                      _isMixed
                          ? _MixedAddButton(
                        showDropdown: _showTypeDropdown,
                        onToggle: _toggleDropdown,
                        onSelect: _addQuestion,
                        typeOptions: _typeOptions,
                      )
                          : ElevatedButton.icon(
                        onPressed: _addQuestion,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add First Question'),
                      ),
                    ],
                  ),
                )
              else ...[
                // ── Question cards ─────────────────────────────────────
                ..._questions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final q = entry.value;
                  return _QuestionCard(
                    index: index,
                    question: q,
                    quizType: q['type'] ?? _quizType,
                    onDelete: () => _removeQuestion(index),
                    onUpdate: (updated) {
                      setState(() => _questions[index] = updated);
                    },
                  );
                }),

                const SizedBox(height: 16),

                // ── Add another question ───────────────────────────────
                _isMixed
                    ? _MixedAddButton(
                  showDropdown: _showTypeDropdown,
                  onToggle: _toggleDropdown,
                  onSelect: _addQuestion,
                  typeOptions: _typeOptions,
                  outlined: true,
                )
                    : OutlinedButton.icon(
                  onPressed: _addQuestion,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Question'),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48)),
                ),
              ],

              const SizedBox(height: 24),

              if (_questions.isNotEmpty && !_isSaved)
                PrimaryButton(
                  text: 'Save Quiz',
                  onPressed: _saveQuiz,
                  icon: Icons.save_rounded,
                ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Mixed type Add Question button with dropdown ──────────────────────────
class _MixedAddButton extends StatelessWidget {
  final bool showDropdown;
  final VoidCallback onToggle;
  final Function(String) onSelect;
  final List<Map<String, dynamic>> typeOptions;
  final bool outlined;

  const _MixedAddButton({
    required this.showDropdown,
    required this.onToggle,
    required this.onSelect,
    required this.typeOptions,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: onToggle,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            decoration: BoxDecoration(
              color: outlined ? Colors.transparent : AppTheme.primary,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.primary, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, size: 20,
                    color: outlined ? AppTheme.primary : Colors.white),
                const SizedBox(width: 8),
                Text('Add Question',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                        color: outlined ? AppTheme.primary : Colors.white)),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: showDropdown ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(Icons.keyboard_arrow_down_rounded, size: 20,
                      color: outlined ? AppTheme.primary : Colors.white),
                ),
              ],
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          height: showDropdown ? null : 0,
          child: showDropdown
              ? Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.divider),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              children: typeOptions.asMap().entries.map((entry) {
                final i = entry.key;
                final opt = entry.value;
                final isLast = i == typeOptions.length - 1;
                return GestureDetector(
                  onTap: () => onSelect(opt['type'] as String),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : Border(bottom: BorderSide(color: AppTheme.divider, width: 1)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: (opt['color'] as Color).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(opt['icon'] as IconData,
                              color: opt['color'] as Color, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(opt['label'] as String,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark)),
                            const SizedBox(height: 2),
                            Text(opt['sub'] as String,
                                style: const TextStyle(
                                    fontSize: 11, color: AppTheme.textLight)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

// ─── Individual question card ──────────────────────────────────────────────
class _QuestionCard extends StatefulWidget {
  final int index;
  final Map<String, dynamic> question;
  final String quizType;
  final VoidCallback onDelete;
  final Function(Map<String, dynamic>) onUpdate;

  const _QuestionCard({
    required this.index,
    required this.question,
    required this.quizType,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  late TextEditingController _qCtrl;
  late List<TextEditingController> _optionCtrls;
  late int _correctOption;

  String get _typeLabel {
    switch (widget.quizType) {
      case 'mcq':       return 'MCQ';
      case 'truefalse': return 'True / False';
      case 'short':     return 'Short Answer';
      case 'long':      return 'Long Answer';
      default:          return 'Question';
    }
  }

  Color get _typeColor {
    switch (widget.quizType) {
      case 'mcq':       return const Color(0xFF3B82F6);
      case 'truefalse': return const Color(0xFF22C55E);
      case 'short':     return const Color(0xFF8B5CF6);
      case 'long':      return const Color(0xFFF97316);
      default:          return AppTheme.primary;
    }
  }

  @override
  void initState() {
    super.initState();
    _qCtrl = TextEditingController(text: widget.question['question']);
    _correctOption = widget.question['correct'] ?? 0;
    final options = widget.question['options'] as List<dynamic>;
    _optionCtrls = options.map((o) => TextEditingController(text: o.toString())).toList();
  }

  @override
  void dispose() {
    _qCtrl.dispose();
    for (var c in _optionCtrls) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ───────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 28, height: 28,
                decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
                child: Center(
                  child: Text('${widget.index + 1}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 10),
              const Text('Question',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _typeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_typeLabel,
                    style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w700, color: _typeColor)),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 20),
                onPressed: widget.onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Question text field ───────────────────────────────────────
          TextField(
            controller: _qCtrl,
            maxLines: 2,
            onChanged: (v) => widget.onUpdate({...widget.question, 'question': v}),
            decoration: InputDecoration(
              hintText: 'Enter your question here...',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppTheme.divider)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppTheme.divider)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
              filled: true,
              fillColor: AppTheme.background,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),

          // ── MCQ options ───────────────────────────────────────────────
          if (widget.quizType == 'mcq') ...[
            const SizedBox(height: 12),
            const Text('Options',
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
            const SizedBox(height: 8),
            ...List.generate(_optionCtrls.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Radio<int>(
                      value: i,
                      groupValue: _correctOption,
                      onChanged: (v) {
                        setState(() => _correctOption = v!);
                        widget.onUpdate({...widget.question, 'correct': v});
                      },
                      activeColor: AppTheme.success,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _optionCtrls[i],
                        onChanged: (v) {
                          final updatedOpts = _optionCtrls.map((c) => c.text).toList();
                          widget.onUpdate({...widget.question, 'options': updatedOpts});
                        },
                        decoration: InputDecoration(
                          hintText: 'Option ${i + 1}',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppTheme.divider)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppTheme.divider)),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppTheme.primary)),
                          filled: true,
                          fillColor: AppTheme.background,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const Text('● Select the correct answer using the radio button',
                style: TextStyle(fontSize: 10, color: AppTheme.textLight)),
          ],

          // ── True / False options ──────────────────────────────────────
          if (widget.quizType == 'truefalse') ...[
            const SizedBox(height: 12),
            const Text('Correct Answer',
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
            const SizedBox(height: 8),
            Row(
              children: ['True', 'False'].asMap().entries.map((e) {
                final selected = _correctOption == e.key;
                final isTrue = e.value == 'True';
                final color = isTrue ? AppTheme.success : AppTheme.error;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _correctOption = e.key);
                      widget.onUpdate({...widget.question, 'correct': e.key});
                    },
                    child: Container(
                      margin: EdgeInsets.only(right: e.key == 0 ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? color.withOpacity(0.1) : AppTheme.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selected ? color : AppTheme.divider),
                      ),
                      child: Center(
                        child: Text(e.value,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected ? color : AppTheme.textMedium)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          // ── Short / Long answer hint ───────────────────────────────────
          if (widget.quizType == 'short' || widget.quizType == 'long') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Row(
                children: [
                  Icon(
                      widget.quizType == 'short'
                          ? Icons.short_text_rounded
                          : Icons.article_outlined,
                      size: 16, color: AppTheme.textLight),
                  const SizedBox(width: 8),
                  Text(
                      widget.quizType == 'short'
                          ? 'Students will type a short answer'
                          : 'Students will write a detailed answer',
                      style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Launch Quiz Modal Bottom Sheet ───────────────────────────────────────────
class _LaunchQuizModal extends StatefulWidget {
  final String quizTitle;
  const _LaunchQuizModal({required this.quizTitle});

  @override
  State<_LaunchQuizModal> createState() => _LaunchQuizModalState();
}

class _LaunchQuizModalState extends State<_LaunchQuizModal> {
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

    Navigator.pop(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AccessCodeDialog(
        quizTitle: widget.quizTitle.isEmpty ? 'Untitled Quiz' : widget.quizTitle,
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
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: AppTheme.divider, borderRadius: BorderRadius.circular(4)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
            child: Row(
              children: [
                const Text('Launch Quiz',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: AppTheme.textDark, fontFamily: 'Poppins')),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppTheme.textMedium, size: 22),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Divider(color: AppTheme.divider, height: 1),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                              widget.quizTitle.isEmpty ? 'Untitled Quiz' : widget.quizTitle,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Delivery Method',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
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
                          border: Border.all(
                              color: selected ? AppTheme.primary : AppTheme.divider,
                              width: selected ? 2 : 1),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: selected ? AppTheme.primary : AppTheme.background,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(method['icon'] as IconData,
                                  color: selected ? Colors.white : AppTheme.textLight, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(method['title'] as String,
                                      style: TextStyle(
                                          fontSize: 14, fontWeight: FontWeight.w700,
                                          color: selected ? AppTheme.primary : AppTheme.textDark)),
                                  const SizedBox(height: 2),
                                  Text(method['subtitle'] as String,
                                      style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                                ],
                              ),
                            ),
                            if (selected)
                              const Icon(Icons.check_circle_rounded, color: AppTheme.primary, size: 20),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                  const Text('Quiz Settings',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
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
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: _liveDurationCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: 'e.g. 30',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.primary)),
                                      filled: true, fillColor: AppTheme.background,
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
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: _studentTimeCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: 'e.g. 15',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.divider)),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.primary)),
                                      filled: true, fillColor: AppTheme.background,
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
                        ? const SizedBox(width: 16, height: 16,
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
            Container(
              width: 64, height: 64,
              decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 34),
            ),
            const SizedBox(height: 16),
            const Text('Quiz Launched',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800,
                    color: AppTheme.textDark, fontFamily: 'Poppins')),
            const SizedBox(height: 6),
            const Text('Share this code with students',
                style: TextStyle(fontSize: 13, color: AppTheme.textMedium)),
            const SizedBox(height: 20),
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
                  const Text('Student Access Code',
                      style: TextStyle(fontSize: 12, color: AppTheme.textMedium, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text(widget.code,
                      style: const TextStyle(
                          fontSize: 32, fontWeight: FontWeight.w900,
                          letterSpacing: 6, color: AppTheme.textDark, fontFamily: 'Poppins')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _copyCode,
                icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded, size: 18),
                label: Text(_copied ? 'Copied!' : 'Copy Code',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontFamily: 'Poppins', fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _copied ? AppTheme.success : AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(
                    context, '/library', (r) => r.settings.name == '/home');
              },
              child: const Text('Close',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
            ),
          ],
        ),
      ),
    );
  }
}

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