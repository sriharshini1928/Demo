/// Community discussion comment attached to a [ServiceRequest].
class RequestComment {
  const RequestComment({
    required this.id,
    required this.requestId,
    required this.authorId,
    required this.authorName,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String requestId;
  final String authorId;
  final String authorName;
  final String body;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'authorId': authorId,
        'authorName': authorName,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RequestComment.fromJson(Map<String, dynamic> json) => RequestComment(
        id: json['id'] as String? ?? '',
        requestId: json['requestId'] as String? ?? '',
        authorId: json['authorId'] as String? ?? '',
        authorName: json['authorName'] as String? ?? 'Resident',
        body: json['body'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
