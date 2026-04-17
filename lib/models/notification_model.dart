class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String? fromUserId;
  final String? transactionId;
  final String type;
  final bool isRead;
  final DateTime timestamp;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.fromUserId,
    this.transactionId,
    this.type = 'general',
    this.isRead = false,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) {
    return NotificationModel(
      id: docId,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      fromUserId: map['fromUserId'],
      transactionId: map['transactionId'],
      type: map['type'] ?? 'general',
      isRead: map['isRead'] ?? false,
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'fromUserId': fromUserId,
      'transactionId': transactionId,
      'type': type,
      'isRead': isRead,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    String? fromUserId,
    String? transactionId,
    String? type,
    bool? isRead,
    DateTime? timestamp,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      fromUserId: fromUserId ?? this.fromUserId,
      transactionId: transactionId ?? this.transactionId,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
