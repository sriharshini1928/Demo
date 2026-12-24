import 'enums.dart';

/// Append-only audit entry recording a status transition on a request.
class StatusHistoryEntry {
  const StatusHistoryEntry({
    required this.id,
    required this.toStatus,
    required this.changedById,
    required this.changedByName,
    required this.note,
    required this.timestamp,
    this.fromStatus,
  });

  final String id;
  final RequestStatus? fromStatus;
  final RequestStatus toStatus;
  final String changedById;
  final String changedByName;
  final String note;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromStatus': fromStatus?.name,
        'toStatus': toStatus.name,
        'changedById': changedById,
        'changedByName': changedByName,
        'note': note,
        'timestamp': timestamp.toIso8601String(),
      };

  factory StatusHistoryEntry.fromJson(Map<String, dynamic> json) =>
      StatusHistoryEntry(
        id: json['id'] as String? ?? '',
        fromStatus: json['fromStatus'] != null
            ? RequestStatus.fromName(json['fromStatus'] as String)
            : null,
        toStatus: RequestStatus.fromName(json['toStatus'] as String?),
        changedById: json['changedById'] as String? ?? '',
        changedByName: json['changedByName'] as String? ?? 'Resident',
        note: json['note'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );
}
