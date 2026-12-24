import 'enums.dart';

/// Volunteer participation record for a [ServiceRequest].
class Participation {
  const Participation({
    required this.id,
    required this.requestId,
    required this.userId,
    required this.userName,
    required this.joinedAt,
    this.status = ParticipationStatus.active,
  });

  final String id;
  final String requestId;
  final String userId;
  final String userName;
  final DateTime joinedAt;
  final ParticipationStatus status;

  Participation copyWith({
    ParticipationStatus? status,
  }) =>
      Participation(
        id: id,
        requestId: requestId,
        userId: userId,
        userName: userName,
        joinedAt: joinedAt,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'userId': userId,
        'userName': userName,
        'joinedAt': joinedAt.toIso8601String(),
        'status': status.name,
      };

  factory Participation.fromJson(Map<String, dynamic> json) => Participation(
        id: json['id'] as String? ?? '',
        requestId: json['requestId'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        userName: json['userName'] as String? ?? 'Volunteer',
        joinedAt: DateTime.tryParse(json['joinedAt'] as String? ?? '') ??
            DateTime.now(),
        status: ParticipationStatus.fromName(json['status'] as String?),
      );
}
