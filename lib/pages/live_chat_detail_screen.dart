import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class LiveChatDetailScreen extends StatefulWidget {
  final String sessionTitle;
  const LiveChatDetailScreen({super.key, this.sessionTitle = 'Biology Q&A'});

  @override
  State<LiveChatDetailScreen> createState() => _LiveChatDetailScreenState();
}

class _LiveChatDetailScreenState extends State<LiveChatDetailScreen>
    with SingleTickerProviderStateMixin {
  final _messageCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _sessionActive = true;
  late TabController _tabController;

  final List<Map<String, dynamic>> _messages = [
    {
      'sender': 'Ali Hassan',
      'initials': 'AH',
      'message': 'Can you explain the difference between mitosis and meiosis?',
      'time': '10:02 AM',
      'pending': false,
      'isTeacher': false,
    },
    {
      'sender': 'Teacher',
      'initials': 'BY',
      'message':
      'Great question! Mitosis produces 2 identical daughter cells, while meiosis produces 4 genetically unique cells.',
      'time': '10:03 AM',
      'pending': false,
      'isTeacher': true,
    },
    {
      'sender': 'Sara Malik',
      'initials': 'SM',
      'message': 'Which one is used for reproduction?',
      'time': '10:04 AM',
      'pending': false,
      'isTeacher': false,
    },
    {
      'sender': 'Anonymous',
      'initials': '?',
      'message': 'I am confused about the DNA replication part.',
      'time': '10:05 AM',
      'pending': true,
      'isTeacher': false,
    },
    {
      'sender': 'Usman Tariq',
      'initials': 'UT',
      'message': 'Will this be on the exam?',
      'time': '10:06 AM',
      'pending': false,
      'isTeacher': false,
    },
  ];

  final String _sessionCode = 'FE7890';
  final int _participantCount = 18;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageCtrl.text.trim().isEmpty) return;
    setState(() {
      _messages.add({
        'sender': 'Teacher',
        'initials': 'BY',
        'message': _messageCtrl.text.trim(),
        'time':
        '${TimeOfDay.now().hour}:${TimeOfDay.now().minute.toString().padLeft(2, '0')} AM',
        'pending': false,
        'isTeacher': true,
      });
      _messageCtrl.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _approveMessage(int index) {
    setState(() => _messages[index]['pending'] = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Message approved and visible to all'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _deleteMessage(int index) {
    setState(() => _messages.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message removed'),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.sessionTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
                fontFamily: 'Poppins',
              ),
            ),
            Text(
              'Session: $_sessionCode • $_participantCount participants',
              style: const TextStyle(fontSize: 10, color: AppTheme.textLight),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _sessionActive
                  ? AppTheme.success.withOpacity(0.1)
                  : AppTheme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _sessionActive ? AppTheme.success : AppTheme.error,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _sessionActive ? 'LIVE' : 'ENDED',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _sessionActive ? AppTheme.success : AppTheme.error,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert_rounded, color: AppTheme.textDark),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            itemBuilder: (_) => [
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(
                      _sessionActive
                          ? Icons.stop_circle_outlined
                          : Icons.play_circle_outlined,
                      size: 18,
                      color: _sessionActive ? AppTheme.error : AppTheme.success,
                    ),
                    const SizedBox(width: 10),
                    Text(_sessionActive ? 'End Session' : 'Resume Session'),
                  ],
                ),
                onTap: () => setState(() => _sessionActive = !_sessionActive),
              ),
              PopupMenuItem(
                child: const Row(
                  children: [
                    Icon(Icons.people_outline, size: 18),
                    SizedBox(width: 10),
                    Text('Participants'),
                  ],
                ),
                onTap: () {},
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textLight,
          indicatorColor: AppTheme.primary,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
            fontSize: 13,
          ),
          tabs: [
            const Tab(text: 'Messages'),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pending'),
                  const SizedBox(width: 6),
                  if (_messages.any((m) => m['pending'] == true))
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_messages.where((m) => m['pending'] == true).length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Divider(height: 1, color: AppTheme.divider),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMessagesTab(),
                _buildPendingTab(),
              ],
            ),
          ),
          if (_sessionActive)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                border: Border(top: BorderSide(color: AppTheme.divider)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageCtrl,
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        color: AppTheme.textDark,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Type a message to students...',
                        hintStyle: const TextStyle(
                            fontSize: 13, color: AppTheme.textLight),
                        filled: true,
                        fillColor: AppTheme.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                          const BorderSide(color: AppTheme.divider),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                          const BorderSide(color: AppTheme.divider),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                              color: AppTheme.primary, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessagesTab() {
    final visibleMessages =
    _messages.where((m) => m['pending'] == false).toList();
    return visibleMessages.isEmpty
        ? EmptyState(
      icon: Icons.chat_bubble_outline_rounded,
      title: 'No messages yet',
      subtitle:
      'Messages from students will appear here once they join the session',
    )
        : ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(16),
      itemCount: visibleMessages.length,
      itemBuilder: (context, index) {
        final msg = visibleMessages[index];
        return _ChatBubble(
          msg: msg,
          onDelete: () {
            final actualIndex = _messages.indexOf(msg);
            _deleteMessage(actualIndex);
          },
        );
      },
    );
  }

  Widget _buildPendingTab() {
    final pendingMessages =
    _messages.where((m) => m['pending'] == true).toList();
    return pendingMessages.isEmpty
        ? EmptyState(
      icon: Icons.pending_outlined,
      title: 'No pending messages',
      subtitle: 'All student messages have been reviewed',
    )
        : ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pendingMessages.length,
      itemBuilder: (context, index) {
        final msg = pendingMessages[index];
        final actualIndex = _messages.indexOf(msg);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border:
            Border.all(color: AppTheme.warning.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor:
                    AppTheme.warning.withOpacity(0.2),
                    child: Text(
                      msg['initials'],
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warning,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    msg['sender'],
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Pending',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.warning,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(msg['message'],
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.textDark)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _deleteMessage(actualIndex),
                      icon: const Icon(Icons.close_rounded,
                          size: 14, color: AppTheme.error),
                      label: const Text('Reject',
                          style: TextStyle(
                              color: AppTheme.error,
                              fontSize: 12,
                              fontFamily: 'Poppins')),
                      style: OutlinedButton.styleFrom(
                        side:
                        const BorderSide(color: AppTheme.error),
                        padding:
                        const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approveMessage(actualIndex),
                      icon: const Icon(Icons.check_rounded, size: 14),
                      label: const Text('Approve',
                          style: TextStyle(
                              fontSize: 12, fontFamily: 'Poppins')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        padding:
                        const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final Map<String, dynamic> msg;
  final VoidCallback onDelete;

  const _ChatBubble({required this.msg, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isTeacher = msg['isTeacher'] == true;
    return Align(
      alignment: isTeacher ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints:
        BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Column(
          crossAxisAlignment:
          isTeacher ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isTeacher)
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppTheme.primary.withOpacity(0.15),
                      child: Text(
                        msg['initials'],
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      msg['sender'],
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMedium,
                      ),
                    ),
                  ],
                ),
              ),
            GestureDetector(
              onLongPress: onDelete,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isTeacher ? AppTheme.primary : AppTheme.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isTeacher ? 16 : 4),
                    bottomRight: Radius.circular(isTeacher ? 4 : 16),
                  ),
                  border: isTeacher
                      ? null
                      : Border.all(color: AppTheme.divider),
                ),
                child: Text(
                  msg['message'],
                  style: TextStyle(
                    fontSize: 13,
                    color: isTeacher ? Colors.white : AppTheme.textDark,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
              child: Text(
                msg['time'],
                style: const TextStyle(
                    fontSize: 10, color: AppTheme.textLight),
              ),
            ),
          ],
        ),
      ),
    );
  }
}