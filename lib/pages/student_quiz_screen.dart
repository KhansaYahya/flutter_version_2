import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';

class StudentQuizScreen extends StatefulWidget {
  final Map<String, dynamic> args;
  const StudentQuizScreen({super.key, required this.args});

  @override
  State<StudentQuizScreen> createState() => _StudentQuizScreenState();
}

class _StudentQuizScreenState extends State<StudentQuizScreen>
    with TickerProviderStateMixin {
  int _currentQuestion = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _quizFinished = false;
  int _score = 0;

  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'What is the powerhouse of the cell?',
      'options': ['Nucleus', 'Mitochondria', 'Ribosome', 'Golgi Body'],
      'correct': 1,
      'explanation':
      'Mitochondria produce ATP through cellular respiration, making them the energy source of cells.',
    },
    {
      'question': 'DNA stands for?',
      'options': [
        'Deoxyribonucleic Acid',
        'Dinitrogen Acid',
        'Dynamic Nuclear Acid',
        'None of the above'
      ],
      'correct': 0,
      'explanation':
      'DNA stands for Deoxyribonucleic Acid, the molecule carrying genetic information.',
    },
    {
      'question': 'Which organ pumps blood through the body?',
      'options': ['Liver', 'Lungs', 'Heart', 'Kidney'],
      'correct': 2,
      'explanation':
      'The heart is the muscular organ responsible for pumping blood throughout the circulatory system.',
    },
    {
      'question': 'How many chromosomes do humans have?',
      'options': ['23', '44', '46', '48'],
      'correct': 2,
      'explanation':
      'Humans have 46 chromosomes arranged in 23 pairs in most body cells.',
    },
    {
      'question': 'Photosynthesis occurs in which organelle?',
      'options': ['Mitochondria', 'Chloroplast', 'Nucleus', 'Vacuole'],
      'correct': 1,
      'explanation':
      'Chloroplasts contain chlorophyll and are the site of photosynthesis in plant cells.',
    },
  ];

  String get _studentName => widget.args['name'] ?? 'Student';
  String get _sessionCode => widget.args['code'] ?? 'FE1234';

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _progressAnimation = Tween<double>(
      begin: 0,
      end: 1 / _questions.length,
    ).animate(CurvedAnimation(
        parent: _progressController, curve: Curves.easeOut));
    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == _questions[_currentQuestion]['correct']) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
        _selectedOption = null;
        _answered = false;
      });
      _progressController.animateTo(
        (_currentQuestion + 1) / _questions.length,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    } else {
      setState(() => _quizFinished = true);
    }
  }

  Color _getOptionColor(int index) {
    if (!_answered) return AppTheme.surface;
    final correct = _questions[_currentQuestion]['correct'];
    if (index == correct) return AppTheme.success.withOpacity(0.12);
    if (index == _selectedOption && index != correct)
      return AppTheme.error.withOpacity(0.12);
    return AppTheme.surface;
  }

  Color _getOptionBorderColor(int index) {
    if (!_answered) {
      return _selectedOption == index ? AppTheme.primary : AppTheme.divider;
    }
    final correct = _questions[_currentQuestion]['correct'];
    if (index == correct) return AppTheme.success;
    if (index == _selectedOption && index != correct) return AppTheme.error;
    return AppTheme.divider;
  }

  @override
  Widget build(BuildContext context) {
    if (_quizFinished) return _buildResultScreen();

    final q = _questions[_currentQuestion];
    final options = q['options'] as List<String>;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushNamedAndRemoveUntil(
            context, AppRoutes.login, (r) => false);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.surface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, color: AppTheme.textDark),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, AppRoutes.login, (r) => false),
          ),
          title: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppTheme.primary,
                child: Text(
                  _studentName.isNotEmpty ? _studentName[0].toUpperCase() : 'S',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_studentName,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                            fontFamily: 'Poppins')),
                    Text('Code: $_sessionCode',
                        style: const TextStyle(
                            fontSize: 10, color: AppTheme.textLight)),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_currentQuestion + 1}/${_questions.length}',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: AnimatedBuilder(
              animation: _progressAnimation,
              builder: (_, __) {
                return LinearProgressIndicator(
                  value: (_currentQuestion + 1) / _questions.length,
                  backgroundColor: AppTheme.divider,
                  color: AppTheme.primary,
                  minHeight: 5,
                );
              },
            ),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Question ${_currentQuestion + 1}',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppTheme.success, size: 14),
                        const SizedBox(width: 4),
                        Text('$_score pts',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.success)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryDark, AppTheme.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📚', style: TextStyle(fontSize: 28)),
                    const SizedBox(height: 12),
                    Text(
                      q['question'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.4,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Choose your answer:',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMedium)),
              const SizedBox(height: 12),
              ...options.asMap().entries.map((entry) {
                final i = entry.key;
                final label = ['A', 'B', 'C', 'D'][i];
                final isCorrect = i == q['correct'];
                final isSelected = _selectedOption == i;
                return GestureDetector(
                  onTap: () => _selectOption(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _getOptionColor(i),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: _getOptionBorderColor(i),
                          width: _answered && (isCorrect || isSelected) ? 2 : 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _answered
                                ? (isCorrect
                                ? AppTheme.success
                                : (isSelected
                                ? AppTheme.error
                                : AppTheme.background))
                                : (isSelected
                                ? AppTheme.primary
                                : AppTheme.background),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: _answered && (isCorrect || isSelected)
                                ? Icon(
                              isCorrect
                                  ? Icons.check_rounded
                                  : Icons.close_rounded,
                              color: Colors.white,
                              size: 16,
                            )
                                : Text(
                              label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.textMedium,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _answered && isCorrect
                                  ? AppTheme.success
                                  : _answered && isSelected
                                  ? AppTheme.error
                                  : AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              if (_answered) ...[
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: (_selectedOption == q['correct']
                        ? AppTheme.success
                        : AppTheme.error)
                        .withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (_selectedOption == q['correct']
                          ? AppTheme.success
                          : AppTheme.error)
                          .withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _selectedOption == q['correct']
                            ? Icons.check_circle_rounded
                            : Icons.info_outline_rounded,
                        color: _selectedOption == q['correct']
                            ? AppTheme.success
                            : AppTheme.error,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedOption == q['correct']
                                  ? 'Correct! 🎉'
                                  : 'Incorrect ❌',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _selectedOption == q['correct']
                                    ? AppTheme.success
                                    : AppTheme.error,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              q['explanation'],
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMedium,
                                  height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  text: _currentQuestion < _questions.length - 1
                      ? 'Next Question →'
                      : 'Finish Quiz 🎉',
                  onPressed: _nextQuestion,
                ),
              ],
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    final percentage = (_score / _questions.length * 100).round();
    Color resultColor;
    String resultEmoji;
    String resultText;

    if (percentage >= 80) {
      resultColor = AppTheme.success;
      resultEmoji = '🏆';
      resultText = 'Excellent Work!';
    } else if (percentage >= 60) {
      resultColor = Colors.blue;
      resultEmoji = '👍';
      resultText = 'Good Job!';
    } else {
      resultColor = AppTheme.warning;
      resultEmoji = '💪';
      resultText = 'Keep Practicing!';
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: resultColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: resultColor, width: 3),
                ),
                child: Center(
                  child: Text(resultEmoji,
                      style: const TextStyle(fontSize: 44)),
                ),
              ),
              const SizedBox(height: 20),
              Text(resultText,
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: resultColor,
                      fontFamily: 'Poppins')),
              const SizedBox(height: 8),
              Text('You scored $_score out of ${_questions.length}',
                  style: const TextStyle(
                      fontSize: 14, color: AppTheme.textLight)),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Column(
                  children: [
                    Text(
                      '$percentage%',
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: resultColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Final Score',
                        style: TextStyle(
                            fontSize: 14, color: AppTheme.textLight)),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: resultColor.withOpacity(0.15),
                        color: resultColor,
                        minHeight: 12,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ResultStat(
                            label: 'Correct',
                            value: '$_score',
                            color: AppTheme.success),
                        _ResultStat(
                            label: 'Wrong',
                            value: '${_questions.length - _score}',
                            color: AppTheme.error),
                        _ResultStat(
                            label: 'Total',
                            value: '${_questions.length}',
                            color: Colors.blue),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Back to Login',
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, AppRoutes.login, (r) => false),
                icon: Icons.login_rounded,
              ),

            ],
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ResultStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: color,
                fontFamily: 'Poppins')),
        Text(label,
            style:
            const TextStyle(fontSize: 12, color: AppTheme.textLight)),
      ],
    );
  }
}
