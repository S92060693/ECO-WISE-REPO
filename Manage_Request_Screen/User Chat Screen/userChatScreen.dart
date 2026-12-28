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
