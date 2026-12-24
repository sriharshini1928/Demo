/// Content moderation report submitted by a resident.
class ContentReport {
  const ContentReport({
    required this.id,
    required this.requestId,
    required this.reporterId,
    required this.reason,
    required this.createdAt,
    this.details = '',
  });

  final String id;
  final String requestId;
  final String reporterId;
  final String reason;
  final String details;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'reporterId': reporterId,
        'reason': reason,
        'details': details,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ContentReport.fromJson(Map<String, dynamic> json) => ContentReport(
        id: json['id'] as String? ?? '',
        requestId: json['requestId'] as String? ?? '',
        reporterId: json['reporterId'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        details: json['details'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
