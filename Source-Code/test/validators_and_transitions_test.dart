import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/models/models.dart';
import 'package:servixa/utils/date_formatter.dart';
import 'package:servixa/utils/status_transitions.dart';
import 'package:servixa/utils/validators.dart';

ServiceRequest _makeRequest({
  RequestStatus status = RequestStatus.open,
  String creatorId = 'creator-1',
  List<String> participantIds = const [],
}) {
  final now = DateTime(2026, 12, 24, 12, 0);
  return ServiceRequest(
    id: 'req-1',
    title: 'Fix leaking tap',
    description: 'Kitchen sink tap has been dripping steadily since morning.',
    category: ServiceCategory.homeRepair,
    neighbourhood: 'Indiranagar',
    locationDetail: '12th Main, near park',
    priority: RequestPriority.medium,
    isUrgent: false,
    status: status,
    creatorId: creatorId,
    creatorName: 'Asha',
    contactPreference: ContactPreference.inAppMessage,
    participantIds: participantIds,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('Validators', () {
    test('email validation accepts valid and rejects malformed addresses', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
    });

    test('password requires length >= 6 with letter and digit', () {
      expect(Validators.password('abc123'), isNull);
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('abcdef'), isNotNull);
      expect(Validators.password('123456'), isNotNull);
    });

    test('request title and description enforce minimum length', () {
      expect(Validators.requestTitle('Fix gate'), isNull);
      expect(Validators.requestTitle('Hi'), isNotNull);
      expect(
        Validators.requestDescription(
          'Need help carrying two heavy boxes upstairs today.',
        ),
        isNull,
      );
      expect(Validators.requestDescription('Too short'), isNotNull);
    });
  });

  group('DateFormatter', () {
    test('relative formatter outputs human readable offsets', () {
      final now = DateTime(2026, 12, 24, 12, 0);
      expect(DateFormatter.relative(now.subtract(const Duration(seconds: 20)), now: now), 'Just now');
      expect(DateFormatter.relative(now.subtract(const Duration(minutes: 15)), now: now), '15m ago');
      expect(DateFormatter.relative(now.subtract(const Duration(hours: 3)), now: now), '3h ago');
      expect(DateFormatter.relative(now.subtract(const Duration(days: 1)), now: now), 'Yesterday');
    });
  });

  group('StatusTransitions', () {
    test('allows valid forward lifecycle transitions only', () {
      expect(StatusTransitions.canTransition(RequestStatus.open, RequestStatus.inProgress), isTrue);
      expect(StatusTransitions.canTransition(RequestStatus.open, RequestStatus.cancelled), isTrue);
      expect(StatusTransitions.canTransition(RequestStatus.open, RequestStatus.resolved), isFalse);
      expect(StatusTransitions.canTransition(RequestStatus.inProgress, RequestStatus.resolved), isTrue);
      expect(StatusTransitions.canTransition(RequestStatus.inProgress, RequestStatus.cancelled), isTrue);
      expect(StatusTransitions.canTransition(RequestStatus.resolved, RequestStatus.open), isFalse);
      expect(StatusTransitions.canTransition(RequestStatus.cancelled, RequestStatus.inProgress), isFalse);
    });

    test('locks terminal states against edits, joins, and transitions', () {
      final resolved = _makeRequest(status: RequestStatus.resolved);
      final cancelled = _makeRequest(status: RequestStatus.cancelled);

      expect(StatusTransitions.checkEdit(request: resolved, userId: 'creator-1').isAllowed, isFalse);
      expect(StatusTransitions.checkEdit(request: cancelled, userId: 'creator-1').isAllowed, isFalse);
      expect(StatusTransitions.checkJoin(request: resolved, userId: 'vol-1').isAllowed, isFalse);
      expect(
        StatusTransitions.checkTransition(
          request: resolved,
          userId: 'creator-1',
          toStatus: RequestStatus.open,
        ).isAllowed,
        isFalse,
      );
    });

    test('blocks creator self-join and duplicate joins', () {
      final open = _makeRequest(participantIds: ['vol-1']);

      expect(StatusTransitions.checkJoin(request: open, userId: 'creator-1').isAllowed, isFalse);
      expect(StatusTransitions.checkJoin(request: open, userId: 'vol-1').isAllowed, isFalse);
      expect(StatusTransitions.checkJoin(request: open, userId: 'vol-2').isAllowed, isTrue);
    });

    test('only creator can transition request status', () {
      final open = _makeRequest();

      expect(
        StatusTransitions.checkTransition(
          request: open,
          userId: 'vol-1',
          toStatus: RequestStatus.inProgress,
        ).isAllowed,
        isFalse,
      );
      expect(
        StatusTransitions.checkTransition(
          request: open,
          userId: 'creator-1',
          toStatus: RequestStatus.inProgress,
        ).isAllowed,
        isTrue,
      );
    });
  });
}
