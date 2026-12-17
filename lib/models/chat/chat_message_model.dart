/// A single message in the customer <-> support thread.
class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.senderType,
    required this.senderName,
    required this.body,
    required this.createdAt,
    this.readAt,
  });

  final int id;

  /// `customer` or `agent`.
  final String senderType;
  final String senderName;
  final String body;
  final String createdAt;
  final String? readAt;

  bool get isCustomer => senderType == 'customer';

  factory ChatMessageModel.fromMap(Map<String, dynamic> map) {
    return ChatMessageModel(
      id: _asInt(map['id']),
      senderType: (map['sender_type'] ?? '').toString(),
      senderName: (map['sender_name'] ?? '').toString(),
      body: (map['body'] ?? '').toString(),
      createdAt: (map['created_at'] ?? '').toString(),
      readAt: map['read_at']?.toString(),
    );
  }

  static int _asInt(dynamic v) {
    if (v is int) return v;
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }
}

/// Parsed response of GET /v2/customer/chat/thread.
class ChatThreadResponse {
  const ChatThreadResponse({required this.messages, required this.lastId});

  final List<ChatMessageModel> messages;
  final int lastId;

  factory ChatThreadResponse.fromMap(Map<String, dynamic> map) {
    final dynamic raw = map['messages'];
    final List<ChatMessageModel> messages = <ChatMessageModel>[];
    if (raw is List) {
      for (final dynamic item in raw) {
        if (item is Map) {
          messages.add(ChatMessageModel.fromMap(item.cast<String, dynamic>()));
        }
      }
    }
    return ChatThreadResponse(
      messages: messages,
      lastId: ChatMessageModel._asInt(map['last_id']),
    );
  }
}
