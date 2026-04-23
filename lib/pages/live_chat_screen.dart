// lib/pages/live_chat_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/dummy_data.dart';
import '../utils/app_theme.dart';

class LiveChatScreen extends StatefulWidget {
  const LiveChatScreen({super.key});

  @override
  State<LiveChatScreen> createState() => _LiveChatScreenState();
}

class _LiveChatScreenState extends State<LiveChatScreen> {
  // ── colors (from AppTheme) ─────────────────────────────────────────────
  static const Color _primary   = AppTheme.liveChatPrimary;
  static const Color _surface   = AppTheme.surface;
  static const Color _bg        = AppTheme.liveChatBg;
  static const Color _textDark  = AppTheme.textDark;
  static const Color _textLight = AppTheme.liveChatTextLight;
  static const Color _divider   = AppTheme.liveChatDivider;

  // ── data (from DummyData) ──────────────────────────────────────────────
  late List<LiveChatSession> _activeChats;
  late List<LiveChatSession> _pastChats;

  @override
  void initState() {
    super.initState();
    // Make mutable copies so we can add/remove at runtime
    _activeChats = List.from(DummyData.initialActiveChats);
    _pastChats   = List.from(DummyData.initialPastChats);
  }

  // ── generate 6-char access code ───────────────────────────────────────
  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = Random();
    return List.generate(6, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  // ── new chat modal ─────────────────────────────────────────────────────
  void _openNewChatModal() {
    if (_activeChats.isNotEmpty) {
      _showFinishFirstDialog();
      return;
    }

    final titleCtrl = TextEditingController();
    final descCtrl  = TextEditingController();
    final formKey   = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NewChatSheet(
        titleCtrl: titleCtrl,
        descCtrl:  descCtrl,
        formKey:   formKey,
        primary:   _primary,
        onCreate: (title, desc) {
          Navigator.pop(context);
          final code = _generateCode();
          setState(() {
            _activeChats.insert(0, LiveChatSession(
              title:        title,
              time:         'Just now',
              participants: 0,
              code:         code,
            ));
          });
          _showChatCreatedDialog(title, code);
        },
      ),
    );
  }

  // ── "finish first" error dialog ────────────────────────────────────────
  void _showFinishFirstDialog() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: _surface,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: Colors.orange, size: 28),
              ),
              const SizedBox(height: 16),
              const Text('Active Chat Exists',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700,
                      color: _textDark, fontFamily: 'Poppins')),
              const SizedBox(height: 8),
              Text(
                'You already have an active chat "${_activeChats.first.title}". Please finish it before creating a new one.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, color: _textLight,
                    fontFamily: 'Poppins', height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textLight,
                        side: const BorderSide(color: _divider),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmFinishChat(_activeChats.first);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Finish Chat',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── confirm finish active chat ─────────────────────────────────────────
  void _confirmFinishChat(LiveChatSession chat) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: _surface,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.stop_circle_outlined,
                    color: Colors.red, size: 28),
              ),
              const SizedBox(height: 16),
              const Text('Finish Chat?',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700,
                      color: _textDark, fontFamily: 'Poppins')),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to finish "${chat.title}"? It will be moved to Past Chats.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, color: _textLight,
                    fontFamily: 'Poppins', height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textLight,
                        side: const BorderSide(color: _divider),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          _activeChats.remove(chat);
                          _pastChats.insert(0, LiveChatSession(
                            title:        chat.title,
                            time:         'Just now',
                            participants: chat.participants,
                          ));
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '"${chat.title}" finished!',
                              style: const TextStyle(fontFamily: 'Poppins'),
                            ),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            margin: const EdgeInsets.all(16),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Finish',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── "Chat Created" success dialog ──────────────────────────────────────
  void _showChatCreatedDialog(String title, String code) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: _surface,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64, height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFF4CAF50),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 32),
              ),
              const SizedBox(height: 20),
              const Text('Chat Created',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700,
                      color: _textDark, fontFamily: 'Poppins')),
              const SizedBox(height: 6),
              const Text('Share this code with students',
                  style: TextStyle(
                      fontSize: 13, color: _textLight,
                      fontFamily: 'Poppins')),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F6FC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _divider),
                ),
                child: Column(
                  children: [
                    const Text('Student Access Code',
                        style: TextStyle(
                            fontSize: 12, color: _textLight,
                            fontFamily: 'Poppins')),
                    const SizedBox(height: 8),
                    Text(code,
                        style: const TextStyle(
                            fontSize: 30, fontWeight: FontWeight.w800,
                            color: _textDark, fontFamily: 'Poppins',
                            letterSpacing: 4)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Code copied!',
                            style: TextStyle(fontFamily: 'Poppins')),
                        backgroundColor: _primary,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.all(16),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy Code',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close',
                    style: TextStyle(
                        fontSize: 14, color: _textLight,
                        fontFamily: 'Poppins')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── open active chat ───────────────────────────────────────────────────
  void _openChatDetail(LiveChatSession chat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ChatDetailScreen(
          chat: chat,
          primary: _primary,
          onFinish: () {
            Navigator.pop(context);
            _confirmFinishChat(chat);
          },
        ),
      ),
    );
  }

  // ── confirm delete past chat ───────────────────────────────────────────
  void _confirmDeletePastChat(LiveChatSession chat) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: _surface,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline_rounded,
                    color: Colors.red, size: 26),
              ),
              const SizedBox(height: 16),
              const Text('Delete Chat?',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700,
                      color: _textDark, fontFamily: 'Poppins')),
              const SizedBox(height: 8),
              Text(
                'Delete "${chat.title}"? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, color: _textLight,
                    fontFamily: 'Poppins', height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textLight,
                        side: const BorderSide(color: _divider),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() => _pastChats.remove(chat));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '"${chat.title}" deleted.',
                              style: const TextStyle(fontFamily: 'Poppins'),
                            ),
                            backgroundColor: Colors.red,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            margin: const EdgeInsets.all(16),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Delete',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: _textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Anonymous Chat',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700,
                    color: _textDark, fontFamily: 'Poppins')),
            Text('Anonymous Q&A and feedback sessions',
                style: TextStyle(
                    fontSize: 11, color: _textLight, fontFamily: 'Poppins')),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: _openNewChatModal,
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 15),
              label: const Text('New Chat',
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
                elevation: 0,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: _divider),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        children: [
          _sectionLabel('Active Chats'),
          const SizedBox(height: 10),
          if (_activeChats.isEmpty)
            _emptyState('No active chats yet.\nTap "New Chat" to start one.')
          else
            ..._activeChats.map((c) => _activeChatCard(c)),

          const SizedBox(height: 26),

          _sectionLabel('Past Chats'),
          const SizedBox(height: 10),
          if (_pastChats.isEmpty)
            _emptyState('No past chats yet.')
          else
            ..._pastChats.map((c) => _pastChatCard(c)),
        ],
      ),
    );
  }

  // ── helpers ────────────────────────────────────────────────────────────
  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
        fontSize: 15, fontWeight: FontWeight.w700,
        color: _textDark, fontFamily: 'Poppins'),
  );

  Widget _emptyState(String msg) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _divider),
    ),
    child: Center(
      child: Text(msg,
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 13, color: _textLight,
              fontFamily: 'Poppins', height: 1.5)),
    ),
  );

  Widget _activeChatCard(LiveChatSession chat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: _primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.chat_bubble_rounded,
                      color: _primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(chat.title,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600,
                              color: _textDark, fontFamily: 'Poppins')),
                      const SizedBox(height: 2),
                      Text(
                        '${chat.time} • ${chat.participants} participants',
                        style: const TextStyle(
                            fontSize: 11, color: _textLight, fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmFinishChat(chat),
                    icon: const Icon(Icons.stop_circle_outlined, size: 15),
                    label: const Text('Finish',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red, width: 1),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _openChatDetail(chat),
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: const Text('Open Chat',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pastChatCard(LiveChatSession chat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.chat_bubble_rounded,
              color: Colors.grey, size: 20),
        ),
        title: Text(chat.title,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600,
                color: _textDark, fontFamily: 'Poppins')),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '${chat.time} • ${chat.participants} participants',
            style: const TextStyle(
                fontSize: 11, color: _textLight, fontFamily: 'Poppins'),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Colors.red, size: 20),
              onPressed: () => _confirmDeletePastChat(chat),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: _textLight),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Chat Detail Screen
// ══════════════════════════════════════════════════════════════════════════════
class _ChatDetailScreen extends StatelessWidget {
  final LiveChatSession chat;
  final Color primary;
  final VoidCallback onFinish;

  const _ChatDetailScreen({
    required this.chat,
    required this.primary,
    required this.onFinish,
  });

  // colors from AppTheme
  static const Color _surface   = AppTheme.surface;
  static const Color _bg        = AppTheme.liveChatBg;
  static const Color _textDark  = AppTheme.textDark;
  static const Color _textLight = AppTheme.liveChatTextLight;
  static const Color _divider   = AppTheme.liveChatDivider;

  @override
  Widget build(BuildContext context) {
    // messages from DummyData
    final messages = DummyData.dummyChatMessages;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: _textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(chat.title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700,
                    color: _textDark, fontFamily: 'Poppins')),
            Text('${chat.participants} participants • Live',
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFF4CAF50), fontFamily: 'Poppins')),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: onFinish,
              icon: const Icon(Icons.stop_circle_outlined,
                  size: 15, color: Colors.red),
              label: const Text('Finish',
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: Colors.red, fontFamily: 'Poppins')),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: _divider),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];
                return Align(
                  alignment: m.isMine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: m.isMine ? primary : _surface,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(m.isMine ? 16 : 4),
                        bottomRight: Radius.circular(m.isMine ? 4 : 16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 6, offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!m.isMine)
                          Text(m.sender,
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: primary,
                                  fontFamily: 'Poppins')),
                        if (!m.isMine) const SizedBox(height: 2),
                        Text(m.msg,
                            style: TextStyle(
                                fontSize: 13,
                                color: m.isMine ? Colors.white : _textDark,
                                fontFamily: 'Poppins',
                                height: 1.4)),
                        const SizedBox(height: 4),
                        Text(m.time,
                            style: TextStyle(
                                fontSize: 10,
                                color: m.isMine
                                    ? Colors.white.withOpacity(0.65)
                                    : _textLight,
                                fontFamily: 'Poppins')),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ── message input bar ────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: _surface,
              border: Border(top: BorderSide(color: _divider)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F6FC),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _divider),
                    ),
                    child: const Text('Type a message...',
                        style: TextStyle(
                            fontSize: 13, color: _textLight,
                            fontFamily: 'Poppins')),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  New Chat Bottom Sheet
// ══════════════════════════════════════════════════════════════════════════════
class _NewChatSheet extends StatefulWidget {
  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final GlobalKey<FormState> formKey;
  final Color primary;
  final void Function(String title, String desc) onCreate;

  const _NewChatSheet({
    required this.titleCtrl,
    required this.descCtrl,
    required this.formKey,
    required this.primary,
    required this.onCreate,
  });

  @override
  State<_NewChatSheet> createState() => _NewChatSheetState();
}

class _NewChatSheetState extends State<_NewChatSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 380));
    _slide = Tween<double>(begin: 60, end: 0).animate(
        CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _fade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.formKey.currentState!.validate()) {
      widget.onCreate(
        widget.titleCtrl.text.trim(),
        widget.descCtrl.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Opacity(
        opacity: _fade.value,
        child: Transform.translate(
          offset: Offset(0, _slide.value),
          child: child,
        ),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: bottom),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Form(
              key: widget.formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDDDDD),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              widget.primary,
                              widget.primary.withOpacity(0.7),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.chat_bubble_outline_rounded,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Create Anonymous Chat',
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700,
                                  color: Color(0xFF1A1A2E),
                                  fontFamily: 'Poppins')),
                          Text('Students join anonymously',
                              style: TextStyle(
                                  fontSize: 11, color: Color(0xFF9E9E9E),
                                  fontFamily: 'Poppins')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _fieldLabel('Chat Title'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: widget.titleCtrl,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(
                        fontSize: 14, fontFamily: 'Poppins',
                        color: Color(0xFF1A1A2E)),
                    decoration: _inputDecoration(
                        hint: 'e.g., Weekly Q&A Session',
                        icon: Icons.title_rounded),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter a chat title'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _fieldLabel('Description'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: widget.descCtrl,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(
                        fontSize: 14, fontFamily: 'Poppins',
                        color: Color(0xFF1A1A2E)),
                    decoration: _inputDecoration(
                        hint: 'Optional description for students',
                        icon: Icons.notes_rounded),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF9E9E9E),
                            side: const BorderSide(color: Color(0xFFDDDDDD)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Cancel',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600,
                                  fontFamily: 'Poppins')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.rocket_launch_rounded, size: 16),
                              SizedBox(width: 6),
                              Text('Create Chat',
                                  style: TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w600,
                                      fontFamily: 'Poppins')),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) => Text(
    label,
    style: const TextStyle(
        fontSize: 13, fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A2E), fontFamily: 'Poppins'),
  );

  InputDecoration _inputDecoration(
      {required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
          fontSize: 13, color: Color(0xFFBDBDBD), fontFamily: 'Poppins'),
      prefixIcon: Icon(icon, size: 18, color: widget.primary.withOpacity(0.6)),
      filled: true,
      fillColor: const Color(0xFFF8F6FC),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEEEEEE))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEEEEEE))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: widget.primary, width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1.5)),
    );
  }
}