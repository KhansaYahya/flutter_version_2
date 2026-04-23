import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';
import '../models/dummy_data.dart';
import 'live_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  void _onNavTap(int index) {
    switch (index) {
      case 0:
        setState(() => _currentIndex = 0);
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.library);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.reports);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(child: _buildExplorePage()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.surface,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textLight,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
        unselectedLabelStyle: const TextStyle(fontSize: 11, fontFamily: 'Poppins'),
        elevation: 10,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.library_books_outlined), activeIcon: Icon(Icons.library_books), label: 'Library'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), activeIcon: Icon(Icons.bar_chart), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildExplorePage() {
    return CustomScrollView(
      slivers: [
        // App Bar
        SliverAppBar(
          floating: true,
          backgroundColor: AppTheme.surface,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.loop_rounded, color: AppTheme.primary, size: 20),
              ),
              const SizedBox(width: 8),
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(text: 'Feed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark, fontFamily: 'Poppins')),
                    TextSpan(text: 'Echo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.primary, fontFamily: 'Poppins')),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: AppTheme.textDark),
              onPressed: () {},
            ),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.primary,
                  child: const Text('B', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, color: AppTheme.divider),
          ),
        ),

        SliverToBoxAdapter(
          child: Column(
            children: [
              // Welcome Banner
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryDark, AppTheme.primary],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Welcome back! 🚀',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Poppins'),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Monitor your classroom\'s progress and engage students through interactive activities.',
                            style: TextStyle(fontSize: 12, color: Colors.white70, fontFamily: 'Poppins', height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ),

              // Quick Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Quick Actions', subtitle: 'Start engaging your classroom'),
                    const SizedBox(height: 14),

                    // Row 1: Create Quiz + Live Chat (equal width)
                    Row(
                      children: [
                        Expanded(
                          child: FeatureCard(
                            icon: Icons.add_circle_outline_rounded,
                            title: 'Create Quiz',
                            subtitle: 'Design a new quiz',
                            iconBg: const Color(0xFFF3E5F5),
                            iconColor: AppTheme.primary,
                            onTap: () => Navigator.pushNamed(context, AppRoutes.createQuiz),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: FeatureCard(
                              icon: Icons.chat_bubble_outline_rounded,
                              title: 'Live Chat',
                              subtitle: 'Interactive session',
                              iconBg: const Color(0xFFE3F2FD),
                              iconColor: Colors.blue,
                              onTap: () => Navigator.push(
                                  context, MaterialPageRoute(builder: (_) => const LiveChatScreen())
                              ),
                            )
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Exit Ticket — full width
                    FeatureCard(
                      icon: Icons.receipt_long_outlined,
                      title: 'Exit Ticket',
                      subtitle: 'Collect anonymous end-of-session feedback from students',
                      iconBg: const Color(0xFFE8F5E9),
                      iconColor: AppTheme.success,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.exitTicket),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Recent Activity
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Recent Activity',
                      subtitle: 'Latest classroom actions',
                      trailing: TextButton(
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.reports),
                        child: const Text('View All', style: TextStyle(color: AppTheme.primary, fontSize: 13)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.divider),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: DummyData.recentActivity.length,
                        separatorBuilder: (_, __) => Divider(height: 1, color: AppTheme.divider),
                        itemBuilder: (context, index) {
                          final item = DummyData.recentActivity[index];
                          return ListTile(
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(_getActivityIcon(item['icon']), color: AppTheme.primary, size: 18),
                            ),
                            title: Text(item['title'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                            subtitle: Text(item['subtitle'], style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                            trailing: Text(item['time'], style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Analytics / Stats Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Analytics', subtitle: 'Your classroom performance'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: StatCard(value: '4', label: 'Total Quizzes', icon: Icons.quiz_outlined)),
                        const SizedBox(width: 10),
                        Expanded(child: StatCard(value: '89', label: 'Students Joined', icon: Icons.people_outline_rounded)),
                        const SizedBox(width: 10),
                        Expanded(child: StatCard(value: '81%', label: 'Avg Score', icon: Icons.trending_up_rounded)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'quiz': return Icons.quiz_outlined;
      case 'exit': return Icons.receipt_long_outlined;
      case 'race': return Icons.rocket_launch_rounded;
      case 'chat': return Icons.chat_bubble_outline_rounded;
      default: return Icons.circle_outlined;
    }
  }
}
