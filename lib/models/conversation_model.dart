class Conversation {
  final int? id;
  final String conversationName;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int participantCount;
  final DateTime createdAt;

  Conversation({
    this.id,
    required this.conversationName,
    this.lastMessage,
    this.lastMessageTime,
    required this.participantCount,
    required this.createdAt,
  });

  // Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationName': conversationName,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'participantCount': participantCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create Conversation from JSON (from database)
  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as int?,
      conversationName: json['conversationName'] as String,
      lastMessage: json['lastMessage'] as String?,
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.parse(json['lastMessageTime'] as String)
          : null,
      participantCount: json['participantCount'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  // Copy with method for updates
  Conversation copyWith({
    int? id,
    String? conversationName,
    String? lastMessage,
    DateTime? lastMessageTime,
    int? participantCount,
    DateTime? createdAt,
  }) {
    return Conversation(
      id: id ?? this.id,
      conversationName: conversationName ?? this.conversationName,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      participantCount: participantCount ?? this.participantCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
