import 'ai_chat_message.dart';

class AiChatThread {
  const AiChatThread({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  final String title;
  final DateTime updatedAt;
  final List<AiChatMessage> messages;

  AiChatThread copyWith({
    String? id,
    String? title,
    DateTime? updatedAt,
    List<AiChatMessage>? messages,
  }) {
    return AiChatThread(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'updatedAt': updatedAt.toIso8601String(),
      'messages': messages.map((item) => item.toMap()).toList(),
    };
  }

  factory AiChatThread.fromMap(Map<String, dynamic> map) {
    return AiChatThread(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? 'New chat').toString(),
      updatedAt:
          DateTime.tryParse((map['updatedAt'] ?? '').toString()) ??
          DateTime.now(),
      messages: ((map['messages'] ?? const []) as List<dynamic>)
          .map(
            (item) =>
                AiChatMessage.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }
}
