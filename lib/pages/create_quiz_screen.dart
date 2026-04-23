import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';

class CreateQuizScreen extends StatefulWidget {
  const CreateQuizScreen({super.key});

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {

  void _onMethodTap(String method) {
    if (method == 'blank') {
      _showStructureDialog();
    } else if (method == 'import') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Import feature coming soon!'),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showStructureDialog() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Choose Quiz Structure',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const SizedBox(height: 6),
              const Text('Select how you want to structure your quiz',
                  style: TextStyle(fontSize: 13, color: AppTheme.textLight),
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),

              _StructureOption(
                icon: Icons.article_outlined,
                title: 'Single-type quiz',
                subtitle: 'Create a quiz with only one question type (MCQ, True/False, Short, Long)',
                onTap: () {
                  Navigator.pop(context);
                  _showQuestionTypeDialog();
                },
              ),
              const SizedBox(height: 12),
              _StructureOption(
                icon: Icons.layers_outlined,
                title: 'Mixed-type quiz',
                subtitle: 'Create a quiz with multiple question types in the same quiz',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRoutes.quizBuilder, arguments: {'type': 'mixed'});
                },
              ),

              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: AppTheme.textMedium)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuestionTypeDialog() {
    String selectedType = 'mcq';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Choose Question Type',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                  const SizedBox(height: 6),
                  const Text('Select one question type to continue',
                      style: TextStyle(fontSize: 13, color: AppTheme.textLight)),
                  const SizedBox(height: 20),

                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.4,
                    children: [
                      _TypeOption(label: 'Multiple Choice', icon: Icons.radio_button_checked_rounded, selected: selectedType == 'mcq', onTap: () => setModalState(() => selectedType = 'mcq')),
                      _TypeOption(label: 'True / False', icon: Icons.check_rounded, selected: selectedType == 'truefalse', onTap: () => setModalState(() => selectedType = 'truefalse')),
                      _TypeOption(label: 'Short Answer', icon: Icons.short_text_rounded, selected: selectedType == 'short', onTap: () => setModalState(() => selectedType = 'short')),
                      _TypeOption(label: 'Long Answer', icon: Icons.article_outlined, selected: selectedType == 'long', onTap: () => setModalState(() => selectedType = 'long')),
                    ],
                  ),

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel', style: TextStyle(color: AppTheme.textMedium)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, AppRoutes.quizBuilder, arguments: {'type': selectedType});
                          },
                          child: const Text('Continue'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: const FeedEchoAppBar(title: 'Create Quiz'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Header
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.quiz_rounded, color: AppTheme.primary, size: 22),
                  ),
                  const SizedBox(height: 12),
                  const Text('Create a New Quiz',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.accent)),
                  const SizedBox(height: 6),
                  const Text(
                    'Choose how you want to build your assessment.\nStart from scratch or import your content.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppTheme.textLight, height: 1.5),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Blank Quiz — full width prominent card
            _CreateOptionCard(
              tag: 'BUILD FROM SCRATCH',
              title: 'Blank Quiz',
              subtitle: 'Start fresh and build your own quiz with full control over structure, question types, and settings.',
              icon: Icons.edit_note_rounded,
              onTap: () => _onMethodTap('blank'),
            ),

            const SizedBox(height: 16),

            // Import Quiz — full width card
            _CreateOptionCard(
              tag: 'BRING YOUR FILES',
              title: 'Import Quiz',
              subtitle: 'Upload documents or spreadsheets to convert your existing content into a quiz.',
              icon: Icons.upload_file_rounded,
              onTap: () => _onMethodTap('import'),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─── Create Option Card (full width) ─────────────────────────────────────────
class _CreateOptionCard extends StatelessWidget {
  final String tag;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _CreateOptionCard({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF5EEF8),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppTheme.primary, size: 26),
            ),
            const SizedBox(width: 16),
            // Text + button
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tag,
                      style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textLight,
                          letterSpacing: 0.8)),
                  const SizedBox(height: 4),
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 6),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMedium,
                          height: 1.5)),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                      textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins'),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Create'),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, size: 15),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Structure Option ─────────────────────────────────────────────────────────
class _StructureOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _StructureOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: AppTheme.primary, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textLight, height: 1.4)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppTheme.textLight),
          ],
        ),
      ),
    );
  }
}

// ─── Type Option ──────────────────────────────────────────────────────────────
class _TypeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TypeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withOpacity(0.08) : AppTheme.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? AppTheme.primary : AppTheme.divider,
              width: selected ? 2 : 1),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon,
                      color: selected ? AppTheme.primary : AppTheme.textLight,
                      size: 24),
                  const SizedBox(height: 6),
                  Text(label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: selected ? AppTheme.primary : AppTheme.textMedium)),
                ],
              ),
            ),
            if (selected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                      color: AppTheme.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded,
                      color: Colors.white, size: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
