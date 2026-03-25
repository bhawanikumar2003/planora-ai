import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_chat_message.dart';
import '../models/ai_chat_thread.dart';

class AiMemoryStorageService {
  static const _legacyPrefix = 'planora_ai_memory_';
  static const _threadsPrefix = 'planora_ai_threads_';
  static const _activePrefix = 'planora_ai_active_thread_';

  Future<List<AiChatThread>> restoreThreads(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_threadsPrefix$userId');
    if (raw != null && raw.isNotEmpty) {
      final items = jsonDecode(raw) as List<dynamic>;
      return items
          .map(
            (item) =>
                AiChatThread.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }

    final legacyRaw = prefs.getString('$_legacyPrefix$userId');
    if (legacyRaw == null || legacyRaw.isEmpty) return const [];
    final legacyItems = jsonDecode(legacyRaw) as List<dynamic>;
    final messages = legacyItems
        .map(
          (item) =>
              AiChatMessage.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    final thread = AiChatThread(
      id: 'legacy',
      title: _deriveTitle(messages),
      updatedAt: messages.isNotEmpty ? messages.last.createdAt : DateTime.now(),
      messages: messages,
    );
    await saveThreads(userId, [thread]);
    await saveActiveThreadId(userId, thread.id);
    await prefs.remove('$_legacyPrefix$userId');
    return [thread];
  }

  Future<String?> restoreActiveThreadId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_activePrefix$userId');
  }

  Future<void> saveThreads(String userId, List<AiChatThread> threads) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = [...threads]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await prefs.setString(
      '$_threadsPrefix$userId',
      jsonEncode(sorted.map((item) => item.toMap()).toList()),
    );

    final activeId = prefs.getString('$_activePrefix$userId');
    final activeThread = sorted.firstWhere(
      (item) => item.id == activeId,
      orElse: () => sorted.isNotEmpty
          ? sorted.first
          : AiChatThread(
              id: '',
              title: 'New chat',
              updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
              messages: [],
            ),
    );
    await prefs.setString(
      '$_legacyPrefix$userId',
      jsonEncode(activeThread.messages.map((item) => item.toMap()).toList()),
    );
  }

  Future<void> saveActiveThreadId(String userId, String threadId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_activePrefix$userId', threadId);
  }

  Future<List<AiChatMessage>> restoreMessages(String userId) async {
    final threads = await restoreThreads(userId);
    if (threads.isEmpty) return const [];
    final activeId = await restoreActiveThreadId(userId);
    if (activeId == null) return threads.first.messages;
    return threads
        .firstWhere((item) => item.id == activeId, orElse: () => threads.first)
        .messages;
  }

  Future<void> saveMessages(String userId, List<AiChatMessage> messages) async {
    final threads = await restoreThreads(userId);
    final activeId = await restoreActiveThreadId(userId);
    final id = activeId ?? 'default';
    final title = _deriveTitle(messages);
    final nextThread = AiChatThread(
      id: id,
      title: title,
      updatedAt: messages.isNotEmpty ? messages.last.createdAt : DateTime.now(),
      messages: messages,
    );

    final nextThreads = [...threads];
    final index = nextThreads.indexWhere((item) => item.id == id);
    if (index == -1) {
      nextThreads.add(nextThread);
    } else {
      nextThreads[index] = nextThread;
    }
    await saveThreads(userId, nextThreads);
    await saveActiveThreadId(userId, id);
  }

  Future<void> clearMessages(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_legacyPrefix$userId');
    await prefs.remove('$_threadsPrefix$userId');
    await prefs.remove('$_activePrefix$userId');
  }

  String _deriveTitle(List<AiChatMessage> messages) {
    for (final item in messages) {
      if (item.role != 'user') continue;
      final text = item.text.trim();
      if (text.isEmpty) continue;
      return text.length <= 32 ? text : '${text.substring(0, 32)}...';
    }
    return 'New chat';
  }
}
