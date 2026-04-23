import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/dummy_data.dart';
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: () => Navigator.pop(context)),
        title: const Text('Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textDark, fontFamily: 'Poppins')),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textLight,
          indicatorColor: AppTheme.primary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 13),
          tabs: const [Tab(text: 'Quiz Reports'), Tab(text: 'Overview')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildQuizReports(), _buildOverview()],
      ),
    );
  }

  Widget _buildQuizReports() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: DummyData.reportData.length,
      itemBuilder: (context, index) {
        final report = DummyData.reportData[index];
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
              Row(
                children: [
                  Expanded(
                    child: Text(report['quiz'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getScoreColor(report['avgScore']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${report['avgScore']}%',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _getScoreColor(report['avgScore'])),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 12, color: AppTheme.textLight),
                  const SizedBox(width: 4),
                  Text(report['date'], style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                ],
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  _ReportStat(icon: Icons.people_outline, label: 'Students', value: '${report['students']}'),
                  const SizedBox(width: 10),
                  _ReportStat(icon: Icons.check_circle_outline, label: 'Completed', value: '${report['completed']}'),
                  const SizedBox(width: 10),
                  _ReportStat(icon: Icons.trending_up_rounded, label: 'Avg Score', value: '${report['avgScore']}%'),
                ],
              ),

              const SizedBox(height: 14),

              // Score bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Avg Score', style: TextStyle(fontSize: 11, color: AppTheme.textLight)),
                      Text('${report['avgScore']}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _getScoreColor(report['avgScore']))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: report['avgScore'] / 100,
                      backgroundColor: AppTheme.background,
                      color: _getScoreColor(report['avgScore']),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () => _showDetailReport(context, report),
                icon: const Icon(Icons.bar_chart_rounded, size: 14),
                label: const Text('View Detailed Report'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 38), textStyle: const TextStyle(fontSize: 12, fontFamily: 'Poppins')),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverview() {
    final totalStudents = DummyData.reportData.fold(0, (sum, r) => sum + (r['students'] as int));
    final avgScore = (DummyData.reportData.fold(0, (sum, r) => sum + (r['avgScore'] as int)) / DummyData.reportData.length).round();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: [
              StatCard(value: '${DummyData.reportData.length}', label: 'Total Quizzes', icon: Icons.quiz_outlined),
              StatCard(value: '$totalStudents', label: 'Total Students', icon: Icons.people_outline),
              StatCard(value: '$avgScore%', label: 'Overall Avg', icon: Icons.trending_up_rounded),
              StatCard(value: '95%', label: 'Completion Rate', icon: Icons.check_circle_outline),
            ],
          ),

          const SizedBox(height: 20),

          const SectionHeader(title: 'Score Distribution', subtitle: 'Performance across quizzes'),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
            child: Column(
              children: DummyData.reportData.map((report) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(report['quiz'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textDark), overflow: TextOverflow.ellipsis)),
                          Text('${report['avgScore']}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _getScoreColor(report['avgScore']))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: report['avgScore'] / 100,
                          backgroundColor: AppTheme.background,
                          color: _getScoreColor(report['avgScore']),
                          minHeight: 10,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailReport(BuildContext context, Map report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(report['quiz'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark))),
                IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _DetailStat(label: 'Students', value: '${report['students']}', color: Colors.blue),
                _DetailStat(label: 'Completed', value: '${report['completed']}', color: AppTheme.success),
                _DetailStat(label: 'Avg Score', value: '${report['avgScore']}%', color: AppTheme.primary),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Score Breakdown', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
            const SizedBox(height: 10),
            _ScoreBreakdown(label: 'Excellent (90-100%)', count: 8, total: report['students'], color: AppTheme.success),
            _ScoreBreakdown(label: 'Good (70-89%)', count: 9, total: report['students'], color: Colors.blue),
            _ScoreBreakdown(label: 'Average (50-69%)', count: 3, total: report['students'], color: Colors.orange),
            _ScoreBreakdown(label: 'Below Average (<50%)', count: 2, total: report['students'], color: AppTheme.error),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return AppTheme.success;
    if (score >= 70) return Colors.blue;
    if (score >= 50) return AppTheme.warning;
    return AppTheme.error;
  }
}

class _ReportStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ReportStat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            Icon(icon, size: 14, color: AppTheme.primary),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                Text(label, style: const TextStyle(fontSize: 9, color: AppTheme.textLight)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _DetailStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
      ],
    );
  }
}

class _ScoreBreakdown extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _ScoreBreakdown({required this.label, required this.count, required this.total, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMedium)),
          ),
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: count / total, backgroundColor: color.withOpacity(0.15), color: color, minHeight: 8),
            ),
          ),
          const SizedBox(width: 8),
          Text('$count', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
