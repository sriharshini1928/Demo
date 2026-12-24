import 'enums.dart';

/// In-app notification item for Servixa users.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.requestId,
    this.isRead = false,
  });

  final String id;
  final String userId;
  final String? requestId;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        userId: userId,
        requestId: requestId,
        title: title,
        body: body,
        type: type,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'requestId': requestId,
        'title': title,
        'body': body,
        'type': type.name,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        requestId: json['requestId'] as String?,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        type: NotificationType.fromName(json['type'] as String?),
        isRead: json['isRead'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
