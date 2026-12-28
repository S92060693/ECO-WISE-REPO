import 'package:flutter/material.dart';

import '../services/eco_wise_navigation.dart';
import '../widgets/eco_wise_subscreen_scaffold.dart';
import 'contact_officer_chat_screen.dart';
import 'eco_wise_chat_store.dart';

class AdminUserChatsScreen extends StatefulWidget {
  const AdminUserChatsScreen({super.key});

  @override
  State<AdminUserChatsScreen> createState() => _AdminUserChatsScreenState();
}

class _AdminUserChatsScreenState extends State<AdminUserChatsScreen> {
  final EcoWiseChatStore _store = EcoWiseChatStore.instance;
  ChatSenderRole _selectedRoleTab = ChatSenderRole.resident;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  String _previewText(ChatThread thread) {
    final last =
        thread.lastMessage?.text.replaceAll('\n', ' ') ?? 'No messages yet';
    if (last.length <= 42) return last;
    return '${last.substring(0, 39)}...';
  }

  String _formatTime(DateTime? timestamp) {
    if (timestamp == null) return '';
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
@override
  Widget build(BuildContext context) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;
    const borderTint = EcoWiseSubscreenScaffold.borderTint;

    final threads = _store.threadsForRole(_selectedRoleTab);
    final isResidentTab = _selectedRoleTab == ChatSenderRole.resident;

    return EcoWiseSubscreenScaffold(
      title: 'User Chats',
      subtitle: 'View and reply to Resident and Driver conversations.',
      icon: Icons.chat_outlined,
      showNotificationDot: false,
      onChatTap: () {},
      onNotificationsTap: () => EcoWiseNavigation.openNotifications(
        context,
        role: ChatSenderRole.admin,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () =>
                      setState(() => _selectedRoleTab = ChatSenderRole.resident),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: isResidentTab
                          ? primaryGreen
                          : const Color(0xFFECECEC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Residents',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isResidentTab ? primaryYellow : primaryGreen,
                      ),
                    ),
                  ),
                ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () =>
                      setState(() => _selectedRoleTab = ChatSenderRole.driver),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: !isResidentTab
                          ? primaryGreen
                          : const Color(0xFFECECEC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Drivers',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: !isResidentTab ? primaryYellow : primaryGreen,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (threads.isEmpty)
            EcoWiseEmptyStateCard(
              icon: Icons.chat_bubble_outline_rounded,
              title: isResidentTab ? 'No resident chats' : 'No driver chats',
              message: isResidentTab
                  ? 'Resident messages to ECO WISE will appear here.'
                  : 'Truck driver messages to ECO WISE will appear here.',
            )
            else
            Column(
              children: List.generate(threads.length, (index) {
                final thread = threads[index];
                final timeText = _formatTime(thread.lastMessage?.timestamp);

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == threads.length - 1 ? 0 : 12,
                  ),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => ContactOfficerChatScreen(
                              threadId: thread.id,
                              currentRole: thread.role,
                              userName: thread.userName,
                              subtitle: thread.subtitle,
                              isAdminView: true,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderTint),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: primaryGreen.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isResidentTab
                                    ? Icons.person_outline_rounded
                                    : Icons.local_shipping_outlined,
                                color: primaryGreen,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          thread.userName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: primaryGreen,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      if (timeText.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          timeText,
                                          style: const TextStyle(
                                            color: Colors.black45,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _previewText(thread),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: primaryGreen,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}
