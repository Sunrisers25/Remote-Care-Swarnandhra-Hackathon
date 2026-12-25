import 'user_model.dart';

class MessageModel {
  final String id;
  final String patientId;
  final String senderId;
  final String senderName;
  final UserRole senderRole;
  final String recipientId;
  final String recipientName;
  final String content;
  final DateTime timestamp;
  final bool isRead;

  const MessageModel({
    required this.id,
    required this.patientId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    this.recipientId = 'care_team',
    this.recipientName = 'Care Team',
    required this.content,
    DateTime? timestamp,
    DateTime? sentAt,
    this.isRead = false,
  }) : timestamp = timestamp ?? sentAt ?? const _DefaultDateTime();

  DateTime get sentAt => timestamp;

  MessageModel copyWith({
    String? id,
    String? patientId,
    String? senderId,
    String? senderName,
    UserRole? senderRole,
    String? recipientId,
    String? recipientName,
    String? content,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return MessageModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderRole: senderRole ?? this.senderRole,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'senderId': senderId,
        'senderName': senderName,
        'senderRole': senderRole.name,
        'recipientId': recipientId,
        'recipientName': recipientName,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        senderId: json['senderId'] as String,
        senderName: json['senderName'] as String,
        senderRole: UserRole.values.firstWhere(
          (e) => e.name == json['senderRole'],
          orElse: () => UserRole.patient,
        ),
        recipientId: json['recipientId'] as String? ?? 'care_team',
        recipientName: json['recipientName'] as String? ?? 'Care Team',
        content: json['content'] as String,
        timestamp: DateTime.parse((json['timestamp'] ?? json['sentAt']) as String),
        isRead: json['isRead'] as bool? ?? false,
      );
}

class _DefaultDateTime implements DateTime {
  const _DefaultDateTime();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
