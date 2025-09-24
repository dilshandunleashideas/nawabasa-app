class ChatMessage {
  final String id;
  final String content;
  final DateTime timestamp;
  final double confidence;
  final bool isFromUser;

  ChatMessage({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.confidence,
    this.isFromUser = true,
  });

  ChatMessage copyWith({
    String? id,
    String? content,
    DateTime? timestamp,
    double? confidence,
    bool? isFromUser,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      confidence: confidence ?? this.confidence,
      isFromUser: isFromUser ?? this.isFromUser,
    );
  }
}