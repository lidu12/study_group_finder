import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/sessions/data/firestore_sessions_repository.dart';
import 'package:study_group_finder/features/sessions/domain/remote_sessions_repository.dart';
import 'package:study_group_finder/features/sessions/domain/study_session.dart';

void main() {
  late FirestoreSessionsRepository repository;
  late FakeFirebaseFirestore firestore;

  const organizerUid = 'organizer-123';
  const attendeeUid = 'attendee-456';

  const draft = StudySession(
    id: 'draft',
    courseCode: 'SEng3112',
    topic: 'Flutter Exam Review',
    date: '2026-12-17',
    startTime: '14:00',
    endTime: '16:00',
    meetingPlace: 'Campus Library Room 12',
    organizerName: 'Demo Organizer',
    memberNames: [],
    isJoined: false,
    maxParticipants: 2,
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreSessionsRepository(firestore);
  });

  Future<String> createSession() {
    return repository.createSession(
      draft: draft,
      startsAt: DateTime(2026, 12, 17, 14),
      endsAt: DateTime(2026, 12, 17, 16),
      organizerUid: organizerUid,
    );
  }

  test('a created session appears in the feed with its generated ID', () async {
    final id = await createSession();

    final sessions = await repository
        .watchSessions(viewerUid: organizerUid)
        .first;

    expect(sessions, hasLength(1));
    expect(sessions.single.id, id);
    expect(sessions.single.id, isNot(draft.id));
    expect(sessions.single.topic, draft.topic);
    expect(sessions.single.date, '2026-12-17');
    expect(sessions.single.startTime, '14:00');
    expect(sessions.single.isJoined, isTrue);
    expect(sessions.single.memberNames, ['Demo Organizer']);
  });

  test('joining twice adds one attendee and leaving removes them', () async {
    final id = await createSession();

    await repository.joinSession(
      sessionId: id,
      attendeeUid: attendeeUid,
      attendeeName: 'Demo Attendee',
    );

    await repository.joinSession(
      sessionId: id,
      attendeeUid: attendeeUid,
      attendeeName: 'Demo Attendee',
    );

    final joined = (await repository
        .watchSession(sessionId: id, viewerUid: attendeeUid)
        .first)!;

    expect(joined.isJoined, isTrue);
    expect(joined.memberNames, ['Demo Attendee', 'Demo Organizer']);

    await repository.leaveSession(sessionId: id, attendeeUid: attendeeUid);

    final storedSession = await firestore.collection('sessions').doc(id).get();

    final members = Map<String, dynamic>.from(
      storedSession.data()!['members'] as Map,
    );

    expect(members.containsKey(attendeeUid), isFalse);
    expect(members.containsKey(organizerUid), isTrue);
    expect(members.length, 1);
  });

  test('a full session rejects a new attendee', () async {
    final id = await createSession();

    await repository.joinSession(
      sessionId: id,
      attendeeUid: attendeeUid,
      attendeeName: 'Demo Attendee',
    );

    await expectLater(
      repository.joinSession(
        sessionId: id,
        attendeeUid: 'extra-attendee',
        attendeeName: 'Extra Attendee',
      ),
      throwsA(
        isA<SessionWriteException>().having(
          (error) => error.message,
          'message',
          'This session is full.',
        ),
      ),
    );

    final session = (await repository
        .watchSession(sessionId: id, viewerUid: organizerUid)
        .first)!;

    expect(session.memberNames, hasLength(2));
  });

  test('an unknown session ID returns no session', () async {
    final session = await repository
        .watchSession(sessionId: 'missing', viewerUid: organizerUid)
        .first;

    expect(session, isNull);
  });
}
