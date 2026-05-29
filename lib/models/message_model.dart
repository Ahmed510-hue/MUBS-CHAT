class Message {
  final int? id;
  final int conversationId;
  final int senderId;
  final String senderName;
  final String messageText;
  final DateTime sentAt;
  final bool isRead;
  final String? mediaUrl;
  final String messageType; // 'text', 'image', 'file', 'ai_response'

  Message({
    this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.messageText,
    required this.sentAt,
    this.isRead = false,
    this.mediaUrl,
    this.messageType = 'text',
  });

  // Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'senderName': senderName,
      'messageText': messageText,
      'sentAt': sentAt.toIso8601String(),
      'isRead': isRead ? 1 : 0,
      'mediaUrl': mediaUrl,
      'messageType': messageType,
    };
  }

  // Create Message from JSON (from database)
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as int?,
      conversationId: json['conversationId'] as int,
      senderId: json['senderId'] as int,
      senderName: json['senderName'] as String,
      messageText: json['messageText'] as String,
      sentAt: DateTime.parse(json['sentAt'] as String),
      isRead: (json['isRead'] as int) == 1,
      mediaUrl: json['mediaUrl'] as String?,
      messageType: json['messageType'] as String? ?? 'text',
    );
  }

  // Copy with method for updates
  Message copyWith({
    int? id,
    int? conversationId,
    int? senderId,
    String? senderName,
    String? messageText,
    DateTime? sentAt,
    bool? isRead,
    String? mediaUrl,
    String? messageType,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      messageText: messageText ?? this.messageText,
      sentAt: sentAt ?? this.sentAt,
      isRead: isRead ?? this.isRead,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      messageType: messageType ?? this.messageType,
    );
  }
}
