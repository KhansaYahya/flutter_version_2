import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_routes.dart';
import '../widgets/common_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsOn = true;
  bool _darkMode = false;
  bool _emailAlerts = true;

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from FeedEcho?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: const FeedEchoAppBar(title: 'Profile', showBack: true),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Profile header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(bottom: BorderSide(color: AppTheme.divider)),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppTheme.primary,
                        child: const Text('BY', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                          child: const Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('Binte Yahya', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                  const SizedBox(height: 4),
                  const Text('binteyahya@email.com', style: TextStyle(fontSize: 13, color: AppTheme.textLight)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: const Text('👨‍🏫 Teacher', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primary)),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ProfileStat(value: '4', label: 'Quizzes'),
                      Container(width: 1, height: 30, color: AppTheme.divider),
                      _ProfileStat(value: '89', label: 'Students'),
                      Container(width: 1, height: 30, color: AppTheme.divider),
                      _ProfileStat(value: '12', label: 'Sessions'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Settings
            _buildSection(
              title: 'Account',
              children: [
                _SettingTile(icon: Icons.person_outline_rounded, title: 'Edit Profile', onTap: () {}),
                _SettingTile(icon: Icons.lock_outline_rounded, title: 'Change Password', onTap: () {}),
                _SettingTile(icon: Icons.school_outlined, title: 'Institution Settings', onTap: () {}),
              ],
            ),

            const SizedBox(height: 12),

            _buildSection(
              title: 'Preferences',
              children: [
                _ToggleTile(icon: Icons.notifications_outlined, title: 'Push Notifications', value: _notificationsOn, onChanged: (v) => setState(() => _notificationsOn = v)),
                _ToggleTile(icon: Icons.dark_mode_outlined, title: 'Dark Mode', value: _darkMode, onChanged: (v) => setState(() => _darkMode = v)),
                _ToggleTile(icon: Icons.email_outlined, title: 'Email Alerts', value: _emailAlerts, onChanged: (v) => setState(() => _emailAlerts = v)),
              ],
            ),

            const SizedBox(height: 12),

            _buildSection(
              title: 'Support',
              children: [
                _SettingTile(icon: Icons.help_outline_rounded, title: 'Help Center', onTap: () {}),
                _SettingTile(icon: Icons.privacy_tip_outlined, title: 'Privacy Policy', onTap: () {}),
                _SettingTile(icon: Icons.info_outline_rounded, title: 'About FeedEcho', onTap: () {}),
              ],
            ),

            const SizedBox(height: 12),

            // Logout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded, size: 18, color: AppTheme.error),
                label: const Text('Logout', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: AppTheme.error),
                ),
              ),
            ),

            const SizedBox(height: 12),

            const Text('FeedEcho v1.0.0 • The loop of learning', style: TextStyle(fontSize: 11, color: AppTheme.textLight)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textLight, letterSpacing: 0.5)),
        ),
        Container(
          color: AppTheme.surface,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: AppTheme.textMedium),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, color: AppTheme.textDark)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textLight),
      onTap: onTap,
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({required this.icon, required this.title, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: AppTheme.textMedium),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, color: AppTheme.textDark)),
      trailing: Switch(value: value, onChanged: onChanged, activeColor: AppTheme.primary, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
    );
  }
}