import 'enums.dart';
import 'status_history_entry.dart';

/// Core neighbourhood service request entity.
class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.neighbourhood,
    required this.locationDetail,
    required this.priority,
    required this.isUrgent,
    required this.status,
    required this.creatorId,
    required this.creatorName,
    required this.contactPreference,
    required this.createdAt,
    required this.updatedAt,
    this.targetDate,
    this.tags = const [],
    this.imageLabels = const [],
    this.participantIds = const [],
    this.participantNames = const {},
    this.followerIds = const [],
    this.statusHistory = const [],
    this.commentCount = 0,
  });

  final String id;
  final String title;
  final String description;
  final ServiceCategory category;
  final String neighbourhood;
  final String locationDetail;
  final RequestPriority priority;
  final bool isUrgent;
  final RequestStatus status;
  final String creatorId;
  final String creatorName;
  final DateTime? targetDate;
  final ContactPreference contactPreference;
  final List<String> tags;
  final List<String> imageLabels;
  final List<String> participantIds;
  final Map<String, String> participantNames;
  final List<String> followerIds;
  final List<StatusHistoryEntry> statusHistory;
  final int commentCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool isCreator(String userId) => creatorId == userId;
  bool isParticipant(String userId) => participantIds.contains(userId);
  bool isFollower(String userId) => followerIds.contains(userId);
  bool get canEdit => !status.isTerminal;

  ServiceRequest copyWith({
    String? id,
    String? title,
    String? description,
    ServiceCategory? category,
    String? neighbourhood,
    String? locationDetail,
    RequestPriority? priority,
    bool? isUrgent,
    RequestStatus? status,
    String? creatorId,
    String? creatorName,
    DateTime? targetDate,
    bool clearTargetDate = false,
    ContactPreference? contactPreference,
    List<String>? tags,
    List<String>? imageLabels,
    List<String>? participantIds,
    Map<String, String>? participantNames,
    List<String>? followerIds,
    List<StatusHistoryEntry>? statusHistory,
    int? commentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ServiceRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      locationDetail: locationDetail ?? this.locationDetail,
      priority: priority ?? this.priority,
      isUrgent: isUrgent ?? this.isUrgent,
      status: status ?? this.status,
      creatorId: creatorId ?? this.creatorId,
      creatorName: creatorName ?? this.creatorName,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      contactPreference: contactPreference ?? this.contactPreference,
      tags: tags ?? this.tags,
      imageLabels: imageLabels ?? this.imageLabels,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      followerIds: followerIds ?? this.followerIds,
      statusHistory: statusHistory ?? this.statusHistory,
      commentCount: commentCount ?? this.commentCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'neighbourhood': neighbourhood,
        'locationDetail': locationDetail,
        'priority': priority.name,
        'isUrgent': isUrgent,
        'status': status.name,
        'creatorId': creatorId,
        'creatorName': creatorName,
        'targetDate': targetDate?.toIso8601String(),
        'contactPreference': contactPreference.name,
        'tags': tags,
        'imageLabels': imageLabels,
        'participantIds': participantIds,
        'participantNames': participantNames,
        'followerIds': followerIds,
        'statusHistory': statusHistory.map((e) => e.toJson()).toList(),
        'commentCount': commentCount,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    final rawNames = json['participantNames'];
    final names = <String, String>{};
    if (rawNames is Map) {
      for (final entry in rawNames.entries) {
        names[entry.key.toString()] = entry.value.toString();
      }
    }

    final rawHistory = json['statusHistory'];
    final history = <StatusHistoryEntry>[];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map<String, dynamic>) {
          history.add(StatusHistoryEntry.fromJson(item));
        } else if (item is Map) {
          history.add(
            StatusHistoryEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return ServiceRequest(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: ServiceCategory.fromName(json['category'] as String?),
      neighbourhood: json['neighbourhood'] as String? ?? 'Indiranagar',
      locationDetail: json['locationDetail'] as String? ?? '',
      priority: RequestPriority.fromName(json['priority'] as String?),
      isUrgent: json['isUrgent'] as bool? ?? false,
      status: RequestStatus.fromName(json['status'] as String?),
      creatorId: json['creatorId'] as String? ?? '',
      creatorName: json['creatorName'] as String? ?? 'Resident',
      targetDate: json['targetDate'] != null
          ? DateTime.tryParse(json['targetDate'] as String)
          : null,
      contactPreference:
          ContactPreference.fromName(json['contactPreference'] as String?),
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      imageLabels:
          (json['imageLabels'] as List?)?.map((e) => e.toString()).toList() ??
              const [],
      participantIds: (json['participantIds'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      participantNames: names,
      followerIds:
          (json['followerIds'] as List?)?.map((e) => e.toString()).toList() ??
              const [],
      statusHistory: history,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
