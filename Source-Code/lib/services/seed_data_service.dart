import '../models/models.dart';
import 'local_storage_service.dart';
import 'password_hasher.dart';

/// Seeds realistic initial neighbourhood data once on first launch.
class SeedDataService {
  const SeedDataService(this._storage);

  final LocalStorageService _storage;

  static const String demoEmail = 'demo@servixa.app';
  static const String demoPassword = 'Servixa1';

  Future<void> ensureSeeded() {
    return _storage.runTransaction(() async {
      final alreadySeeded = await _storage.readBool(LocalStorageService.seededKey);
      if (alreadySeeded) return;

      final now = DateTime.now();

      final demoSalt = PasswordHasher.generateSalt();
      final ashaSalt = PasswordHasher.generateSalt();
      final rohanSalt = PasswordHasher.generateSalt();

      final users = <AppUser>[
        AppUser(
          id: 'user-demo',
          name: 'Sri Harshini',
          email: demoEmail,
          passwordHash: PasswordHasher.hashPassword(demoPassword, demoSalt),
          passwordSalt: demoSalt,
          neighbourhood: 'Indiranagar',
          phone: '+91 98450 11223',
          bio: 'Community volunteer helping neighbours with repairs and errands.',
          avatarIndex: 0,
          createdAt: now.subtract(const Duration(days: 40)),
        ),
        AppUser(
          id: 'user-asha',
          name: 'Asha Menon',
          email: 'asha@servixa.app',
          passwordHash: PasswordHasher.hashPassword('Asha123', ashaSalt),
          passwordSalt: ashaSalt,
          neighbourhood: 'Indiranagar',
          phone: '+91 98801 44556',
          bio: 'Retired teacher coordinating weekend cleanups and tutoring.',
          avatarIndex: 1,
          createdAt: now.subtract(const Duration(days: 60)),
        ),
        AppUser(
          id: 'user-rohan',
          name: 'Rohan Kulkarni',
          email: 'rohan@servixa.app',
          passwordHash: PasswordHasher.hashPassword('Rohan123', rohanSalt),
          passwordSalt: rohanSalt,
          neighbourhood: 'Koramangala',
          phone: '+91 97410 77889',
          bio: 'DIY enthusiast offering home repairs and tech help.',
          avatarIndex: 2,
          createdAt: now.subtract(const Duration(days: 50)),
        ),
      ];

      final requests = <ServiceRequest>[
        ServiceRequest(
          id: 'req-101',
          title: 'Fix dripping kitchen sink tap',
          description:
              'The brass mixer tap has been dripping steadily since yesterday evening. Looking for a neighbour with a wrench or washer kit to help tighten it.',
          category: ServiceCategory.homeRepair,
          neighbourhood: 'Indiranagar',
          locationDetail: '12th Main, near CMH Park',
          priority: RequestPriority.high,
          isUrgent: true,
          status: RequestStatus.open,
          creatorId: 'user-asha',
          creatorName: 'Asha Menon',
          contactPreference: ContactPreference.inAppMessage,
          tags: ['plumbing', 'kitchen', 'tools'],
          imageLabels: ['Sink valve photo'],
          followerIds: ['user-demo'],
          targetDate: now.add(const Duration(days: 1)),
          statusHistory: [
            StatusHistoryEntry(
              id: 'hist-101-1',
              toStatus: RequestStatus.open,
              changedById: 'user-asha',
              changedByName: 'Asha Menon',
              note: 'Request published to Indiranagar neighbours.',
              timestamp: now.subtract(const Duration(hours: 4)),
            ),
          ],
          commentCount: 1,
          createdAt: now.subtract(const Duration(hours: 4)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        ServiceRequest(
          id: 'req-102',
          title: 'Weekend pocket-park cleanup drive',
          description:
              'Gathering 4–5 volunteers to clear fallen branches, sort dry recyclables, and tidy the benches along 4th Block pocket park.',
          category: ServiceCategory.cleanup,
          neighbourhood: 'Koramangala',
          locationDetail: '4th Block, BDA Complex lane',
          priority: RequestPriority.medium,
          isUrgent: false,
          status: RequestStatus.inProgress,
          creatorId: 'user-rohan',
          creatorName: 'Rohan Kulkarni',
          contactPreference: ContactPreference.phone,
          tags: ['park', 'weekend', 'recycling'],
          imageLabels: ['Park entrance map'],
          participantIds: ['user-demo'],
          participantNames: {'user-demo': 'Sri Harshini'},
          followerIds: ['user-asha'],
          targetDate: now.add(const Duration(days: 2)),
          statusHistory: [
            StatusHistoryEntry(
              id: 'hist-102-1',
              toStatus: RequestStatus.open,
              changedById: 'user-rohan',
              changedByName: 'Rohan Kulkarni',
              note: 'Cleanup request opened.',
              timestamp: now.subtract(const Duration(days: 2)),
            ),
            StatusHistoryEntry(
              id: 'hist-102-2',
              fromStatus: RequestStatus.open,
              toStatus: RequestStatus.inProgress,
              changedById: 'user-rohan',
              changedByName: 'Rohan Kulkarni',
              note: 'Gloves and waste bags arranged; first volunteer joined.',
              timestamp: now.subtract(const Duration(hours: 18)),
            ),
          ],
          commentCount: 1,
          createdAt: now.subtract(const Duration(days: 2)),
          updatedAt: now.subtract(const Duration(hours: 18)),
        ),
        ServiceRequest(
          id: 'req-103',
          title: 'Set up Wi-Fi router and printer for senior resident',
          description:
              'Need calm, step-by-step tech support to connect a new dual-band router and wireless printer so medical reports can be printed easily.',
          category: ServiceCategory.techSupport,
          neighbourhood: 'Indiranagar',
          locationDetail: '6th Cross, Defence Colony',
          priority: RequestPriority.high,
          isUrgent: true,
          status: RequestStatus.open,
          creatorId: 'user-demo',
          creatorName: 'Sri Harshini',
          contactPreference: ContactPreference.inAppMessage,
          tags: ['wifi', 'printer', 'senior'],
          targetDate: now.add(const Duration(days: 1)),
          statusHistory: [
            StatusHistoryEntry(
              id: 'hist-103-1',
              toStatus: RequestStatus.open,
              changedById: 'user-demo',
              changedByName: 'Sri Harshini',
              note: 'Posted on behalf of a neighbour.',
              timestamp: now.subtract(const Duration(hours: 9)),
            ),
          ],
          createdAt: now.subtract(const Duration(hours: 9)),
          updatedAt: now.subtract(const Duration(hours: 9)),
        ),
        ServiceRequest(
          id: 'req-104',
          title: 'Evening math tutoring for Grade 8 student',
          description:
              'Looking for someone comfortable with algebra and linear equations for two 45-minute community study sessions this week.',
          category: ServiceCategory.tutoring,
          neighbourhood: 'Jayanagar',
          locationDetail: '3rd Block Library reading room',
          priority: RequestPriority.medium,
          isUrgent: false,
          status: RequestStatus.open,
          creatorId: 'user-asha',
          creatorName: 'Asha Menon',
          contactPreference: ContactPreference.email,
          tags: ['math', 'grade-8', 'library'],
          targetDate: now.add(const Duration(days: 4)),
          statusHistory: [
            StatusHistoryEntry(
              id: 'hist-104-1',
              toStatus: RequestStatus.open,
              changedById: 'user-asha',
              changedByName: 'Asha Menon',
              note: 'Looking for a volunteer tutor.',
              timestamp: now.subtract(const Duration(days: 1)),
            ),
          ],
          createdAt: now.subtract(const Duration(days: 1)),
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
        ServiceRequest(
          id: 'req-105',
          title: 'Prune overgrown bougainvillea gate arch',
          description:
              'Front gate vines are blocking the footpath light. Secateurs and compost bags are ready—just need an extra pair of hands.',
          category: ServiceCategory.gardening,
          neighbourhood: 'Malleshwaram',
          locationDetail: '8th Cross, Sampige Road',
          priority: RequestPriority.low,
          isUrgent: false,
          status: RequestStatus.resolved,
          creatorId: 'user-rohan',
          creatorName: 'Rohan Kulkarni',
          contactPreference: ContactPreference.inAppMessage,
          tags: ['gardening', 'pruning', 'footpath'],
          participantIds: ['user-asha'],
          participantNames: {'user-asha': 'Asha Menon'},
          statusHistory: [
            StatusHistoryEntry(
              id: 'hist-105-1',
              toStatus: RequestStatus.open,
              changedById: 'user-rohan',
              changedByName: 'Rohan Kulkarni',
              note: 'Request posted.',
              timestamp: now.subtract(const Duration(days: 6)),
            ),
            StatusHistoryEntry(
              id: 'hist-105-2',
              fromStatus: RequestStatus.open,
              toStatus: RequestStatus.inProgress,
              changedById: 'user-rohan',
              changedByName: 'Rohan Kulkarni',
              note: 'Started trimming with Asha.',
              timestamp: now.subtract(const Duration(days: 5)),
            ),
            StatusHistoryEntry(
              id: 'hist-105-3',
              fromStatus: RequestStatus.inProgress,
              toStatus: RequestStatus.resolved,
              changedById: 'user-rohan',
              changedByName: 'Rohan Kulkarni',
              note: 'Gate arch trimmed and footpath cleared cleanly.',
              timestamp: now.subtract(const Duration(days: 4)),
            ),
          ],
          createdAt: now.subtract(const Duration(days: 6)),
          updatedAt: now.subtract(const Duration(days: 4)),
        ),
        ServiceRequest(
          id: 'req-106',
          title: 'Grocery pickup for recovering neighbour',
          description:
              'Short list of fresh fruit, oats, and pharmacy essentials to be dropped at the lobby between 5 PM and 7 PM.',
          category: ServiceCategory.errands,
          neighbourhood: 'HSR Layout',
          locationDetail: 'Sector 2, Maple Residency',
          priority: RequestPriority.high,
          isUrgent: true,
          status: RequestStatus.open,
          creatorId: 'user-rohan',
          creatorName: 'Rohan Kulkarni',
          contactPreference: ContactPreference.phone,
          tags: ['groceries', 'pharmacy', 'delivery'],
          targetDate: now.add(const Duration(hours: 10)),
          statusHistory: [
            StatusHistoryEntry(
              id: 'hist-106-1',
              toStatus: RequestStatus.open,
              changedById: 'user-rohan',
              changedByName: 'Rohan Kulkarni',
              note: 'Urgent errand posted.',
              timestamp: now.subtract(const Duration(hours: 3)),
            ),
          ],
          createdAt: now.subtract(const Duration(hours: 3)),
          updatedAt: now.subtract(const Duration(hours: 3)),
        ),
        ServiceRequest(
          id: 'req-107',
          title: 'Move donated bookshelf to community hall',
          description:
              'Lightweight wooden bookshelf needs carrying down one flight of stairs to the ground floor reading corner.',
          category: ServiceCategory.movingHelp,
          neighbourhood: 'Whitefield',
          locationDetail: 'ITPL Main Road, Brookefield',
          priority: RequestPriority.medium,
          isUrgent: false,
          status: RequestStatus.cancelled,
          creatorId: 'user-demo',
          creatorName: 'Sri Harshini',
          contactPreference: ContactPreference.inAppMessage,
          tags: ['moving', 'bookshelf', 'donation'],
          statusHistory: [
            StatusHistoryEntry(
              id: 'hist-107-1',
              toStatus: RequestStatus.open,
              changedById: 'user-demo',
              changedByName: 'Sri Harshini',
              note: 'Request created.',
              timestamp: now.subtract(const Duration(days: 8)),
            ),
            StatusHistoryEntry(
              id: 'hist-107-2',
              fromStatus: RequestStatus.open,
              toStatus: RequestStatus.cancelled,
              changedById: 'user-demo',
              changedByName: 'Sri Harshini',
              note: 'Building staff helped move it early—closing request.',
              timestamp: now.subtract(const Duration(days: 7)),
            ),
          ],
          createdAt: now.subtract(const Duration(days: 8)),
          updatedAt: now.subtract(const Duration(days: 7)),
        ),
      ];

      final participations = <Participation>[
        Participation(
          id: 'part-1',
          requestId: 'req-102',
          userId: 'user-demo',
          userName: 'Sri Harshini',
          joinedAt: now.subtract(const Duration(hours: 20)),
        ),
        Participation(
          id: 'part-2',
          requestId: 'req-105',
          userId: 'user-asha',
          userName: 'Asha Menon',
          joinedAt: now.subtract(const Duration(days: 5)),
        ),
      ];

      final comments = <RequestComment>[
        RequestComment(
          id: 'cmt-1',
          requestId: 'req-101',
          authorId: 'user-rohan',
          authorName: 'Rohan Kulkarni',
          body: 'I have a spare adjustable wrench and plumber tape if still needed.',
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        RequestComment(
          id: 'cmt-2',
          requestId: 'req-102',
          authorId: 'user-demo',
          authorName: 'Sri Harshini',
          body: 'Bringing extra reusable jute sacks on Saturday morning!',
          createdAt: now.subtract(const Duration(hours: 12)),
        ),
      ];

      final notifications = <AppNotification>[
        AppNotification(
          id: 'notif-1',
          userId: 'user-demo',
          requestId: 'req-101',
          title: 'Urgent request near you',
          body: 'Asha Menon posted "Fix dripping kitchen sink tap" in Indiranagar.',
          type: NotificationType.system,
          createdAt: now.subtract(const Duration(hours: 4)),
        ),
        AppNotification(
          id: 'notif-2',
          userId: 'user-demo',
          requestId: 'req-102',
          title: 'Status moved to In Progress',
          body: 'Weekend pocket-park cleanup drive is now In Progress.',
          type: NotificationType.statusChanged,
          createdAt: now.subtract(const Duration(hours: 18)),
        ),
      ];

      await _storage.writeList(
        LocalStorageService.usersKey,
        users.map((u) => u.toJson()).toList(),
      );
      await _storage.writeList(
        LocalStorageService.requestsKey,
        requests.map((r) => r.toJson()).toList(),
      );
      await _storage.writeList(
        LocalStorageService.participationsKey,
        participations.map((p) => p.toJson()).toList(),
      );
      await _storage.writeList(
        LocalStorageService.commentsKey,
        comments.map((c) => c.toJson()).toList(),
      );
      await _storage.writeList(
        LocalStorageService.notificationsKey,
        notifications.map((n) => n.toJson()).toList(),
      );
      await _storage.writeList(LocalStorageService.reportsKey, []);
      await _storage.writeBool(LocalStorageService.seededKey, true);
    });
  }
}
