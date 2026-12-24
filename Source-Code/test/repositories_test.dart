import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/models/models.dart';
import 'package:servixa/repositories/local_auth_repository.dart';
import 'package:servixa/repositories/local_service_request_repository.dart';
import 'package:servixa/services/local_storage_service.dart';
import 'package:servixa/services/seed_data_service.dart';
import 'package:servixa/services/storage_backend_stub.dart';

void main() {
  late LocalStorageService storage;
  late LocalAuthRepository authRepo;
  late LocalServiceRequestRepository requestRepo;
  late AppUser creator;
  late AppUser volunteer;

  setUp(() async {
    storage = LocalStorageService(backend: InMemoryStorageBackend());
    await SeedDataService(storage).ensureSeeded();
    authRepo = LocalAuthRepository(storage);
    requestRepo = LocalServiceRequestRepository(storage);
    creator = (await authRepo.getUserById('user-demo'))!;
    volunteer = (await authRepo.getUserById('user-asha'))!;
  });

  test('create, join, prevent duplicate/self-join, and withdraw atomically', () async {
    final created = await requestRepo.createRequest(
      creator: creator,
      title: 'Assemble study desk',
      description: 'Need help tightening flat-pack screws for a study desk.',
      category: ServiceCategory.homeRepair,
      neighbourhood: 'Indiranagar',
      locationDetail: '100ft Road',
      priority: RequestPriority.medium,
      isUrgent: false,
      contactPreference: ContactPreference.inAppMessage,
      tags: ['furniture', 'desk'],
    );

    expect(created.status, RequestStatus.open);
    expect(created.statusHistory.length, 1);

    // Creator cannot self-join
    expect(
      () => requestRepo.joinRequest(user: creator, requestId: created.id),
      throwsA(isA<StateError>()),
    );

    // Volunteer joins
    final joined = await requestRepo.joinRequest(
      user: volunteer,
      requestId: created.id,
    );
    expect(joined.participantIds, contains(volunteer.id));

    // Duplicate join blocked
    expect(
      () => requestRepo.joinRequest(user: volunteer, requestId: created.id),
      throwsA(isA<StateError>()),
    );

    // Creator gets notified
    final notifs = await requestRepo.getNotificationsForUser(creator.id);
    expect(
      notifs.any((n) => n.requestId == created.id && n.type == NotificationType.volunteerJoined),
      isTrue,
    );

    // Withdraw works
    final withdrawn = await requestRepo.withdrawFromRequest(
      user: volunteer,
      requestId: created.id,
    );
    expect(withdrawn.participantIds, isNot(contains(volunteer.id)));
  });

  test('status transitions append history and lock terminal states', () async {
    final created = await requestRepo.createRequest(
      creator: creator,
      title: 'Deliver medicines',
      description: 'Quick pharmacy pickup for an elderly resident on 5th Cross.',
      category: ServiceCategory.errands,
      neighbourhood: 'Indiranagar',
      locationDetail: '5th Cross',
      priority: RequestPriority.high,
      isUrgent: true,
      contactPreference: ContactPreference.phone,
    );

    // Non-creator cannot transition
    expect(
      () => requestRepo.transitionStatus(
        actor: volunteer,
        requestId: created.id,
        toStatus: RequestStatus.inProgress,
      ),
      throwsA(isA<StateError>()),
    );

    final inProgress = await requestRepo.transitionStatus(
      actor: creator,
      requestId: created.id,
      toStatus: RequestStatus.inProgress,
      note: 'Volunteer confirmed pickup',
    );
    expect(inProgress.status, RequestStatus.inProgress);
    expect(inProgress.statusHistory.length, 2);

    final resolved = await requestRepo.transitionStatus(
      actor: creator,
      requestId: created.id,
      toStatus: RequestStatus.resolved,
      note: 'Medicines delivered safely',
    );
    expect(resolved.status, RequestStatus.resolved);
    expect(resolved.statusHistory.length, 3);

    // Locked after resolution
    expect(
      () => requestRepo.transitionStatus(
        actor: creator,
        requestId: created.id,
        toStatus: RequestStatus.open,
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('follow toggle, comments, and reports persist cleanly', () async {
    const reqId = 'req-101';
    final toggled = await requestRepo.toggleFollow(user: volunteer, requestId: reqId);
    expect(toggled.isFollower(volunteer.id), isTrue);

    final comment = await requestRepo.addComment(
      author: creator,
      requestId: reqId,
      body: 'I can bring a pipe wrench after 6 PM.',
    );
    expect(comment.body, contains('wrench'));

    final comments = await requestRepo.getComments(reqId);
    expect(comments.any((c) => c.id == comment.id), isTrue);

    final report = await requestRepo.submitReport(
      reporter: volunteer,
      requestId: reqId,
      reason: 'Duplicate listing',
    );
    expect(report.reason, 'Duplicate listing');
  });
}
