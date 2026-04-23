import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';

class SpaceRaceScreen extends StatefulWidget {
  const SpaceRaceScreen({super.key});

  @override
  State<SpaceRaceScreen> createState() => _SpaceRaceScreenState();
}

class _SpaceRaceScreenState extends State<SpaceRaceScreen> {
  int _teamCount = 2;
  final _team1Ctrl = TextEditingController(text: 'Blue Team 🔵');
  final _team2Ctrl = TextEditingController(text: 'Red Team 🔴');

  final List<Map<String, dynamic>> _teams = [
    {'name': 'Blue Team', 'emoji': '🔵', 'color': Colors.blue, 'score': 340, 'members': 12},
    {'name': 'Red Team', 'emoji': '🔴', 'color': Colors.red, 'score': 280, 'members': 11},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: const FeedEchoAppBar(title: 'Space Race'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1A1A3E), Color(0xFF3D1A6E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.rocket_launch_rounded, color: Colors.yellow, size: 24),
                      const SizedBox(width: 10),
                      const Text('Space Race', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Poppins')),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.yellow.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                        child: const Text('LIVE', style: TextStyle(color: Colors.yellow, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Engage students through competitive team-based quizzes', style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Teams Scoreboard
            const SectionHeader(title: 'Team Scoreboard', subtitle: 'Live competition progress'),
            const SizedBox(height: 14),

            Row(
              children: _teams.map((team) {
                final isLeading = team == _teams.reduce((a, b) => a['score'] > b['score'] ? a : b);
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: team == _teams.first ? 8 : 0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (team['color'] as Color).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isLeading ? team['color'] as Color : AppTheme.divider,
                        width: isLeading ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        if (isLeading)
                          const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD700), size: 20),
                        Text(team['emoji'], style: const TextStyle(fontSize: 28)),
                        const SizedBox(height: 6),
                        Text(team['name'], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: team['color'] as Color)),
                        const SizedBox(height: 4),
                        Text('${team['score']} pts', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textDark)),
                        const SizedBox(height: 4),
                        Text('${team['members']} members', style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: team['score'] / 400,
                            backgroundColor: (team['color'] as Color).withOpacity(0.2),
                            color: team['color'] as Color,
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Race visual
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
                  const Text('Race Progress', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                  const SizedBox(height: 16),
                  ..._teams.map((team) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${team['emoji']} ${team['name']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                              Text('${team['score']} pts', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: team['color'] as Color)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Stack(
                            children: [
                              Container(height: 20, decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10))),
                              FractionallySizedBox(
                                widthFactor: team['score'] / 400,
                                child: Container(
                                  height: 20,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [(team['color'] as Color).withOpacity(0.6), team['color'] as Color]),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: Text(team['emoji'], style: const TextStyle(fontSize: 12)),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Setup new race
            const SectionHeader(title: 'Setup New Race', subtitle: 'Configure teams for a new Space Race'),
            const SizedBox(height: 14),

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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Number of Teams', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                      Row(
                        children: [2, 3, 4].map((n) {
                          final sel = _teamCount == n;
                          return GestureDetector(
                            onTap: () => setState(() => _teamCount = n),
                            child: Container(
                              margin: const EdgeInsets.only(left: 6),
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: sel ? AppTheme.primary : AppTheme.background,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: sel ? AppTheme.primary : AppTheme.divider),
                              ),
                              child: Center(child: Text('$n', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: sel ? Colors.white : AppTheme.textMedium))),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(label: 'Team 1 Name', hint: 'e.g. Blue Team 🔵', controller: _team1Ctrl),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Team 2 Name', hint: 'e.g. Red Team 🔴', controller: _team2Ctrl),
                ],
              ),
            ),

            const SizedBox(height: 24),

            PrimaryButton(
              text: 'Start Space Race',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Space Race started! Share the code with students.'),
                    backgroundColor: AppTheme.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
              icon: Icons.rocket_launch_rounded,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
