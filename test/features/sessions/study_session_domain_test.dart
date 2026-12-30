import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/profile/presentation/profile_provider.dart';
import 'package:study_group_finder/features/sessions/domain/sessions_repository.dart';
import 'package:study_group_finder/features/sessions/domain/study_session.dart';
import 'package:study_group_finder/features/sessions/presentation/sessions_provider.dart';

const _baseSession = StudySession(
  id: 'sess_domain',
  courseCode: 'CS3101',
  topic: 'Kernel Scheduling',
  date: '2099-02-01',
  startTime: '10:00',
  endTime: '12:00',
  meetingPlace: 'Library',
  organizerName: 'Rediet',
  memberNames: ['Rediet'],
  isJoined: false,
  maxParticipants: 2,
);

void main() {
  group('StudySessionDomain', () {
    test('isFull and canToggleRsvp enforce maxParticipants', () {
      expect(_baseSession.isFull, isFalse);
      expect(_baseSession.canToggleRsvp, isTrue);

      final fullNotJoined = _baseSession.copyWith(
        memberNames: ['Rediet', 'Tesnim'],
        isJoined: false,
      );
      expect(fullNotJoined.isFull, isTrue);
      expect(fullNotJoined.canToggleRsvp, isFalse);

      final fullAndJoined = fullNotJoined.copyWith(isJoined: true);
      expect(fullAndJoined.isFull, isTrue);
      expect(fullAndJoined.canToggleRsvp, isTrue);
    });

    test('attendeesFor replaces slot 0 with currentUserName when joined', () {
      final notJoined = _baseSession.attendeesFor('Current User');
      expect(notJoined.length, 1);
      expect(notJoined.single.name, 'Rediet');
      expect(notJoined.single.isCurrentUser, isFalse);

      final joined = _baseSession
          .copyWith(isJoined: true, memberNames: ['Stale Name', 'Rediet'])
          .attendeesFor('Current User');
      expect(joined[0].name, 'Current User');
      expect(joined[0].isCurrentUser, isTrue);
      expect(joined[1].name, 'Rediet');
      expect(joined[1].isCurrentUser, isFalse);
    });

    test('toggledRsvp joins, leaves, and refuses full sessions', () {
      final joined = _baseSession.toggledRsvp('Lidiya');
      expect(joined.isJoined, isTrue);
      expect(joined.memberNames, ['Lidiya', 'Rediet']);

      final full = _baseSession.copyWith(
        isJoined: false,
        memberNames: ['Rediet', 'Tesnim'],
      );
      expect(full.toggledRsvp('Lidiya'), full);

      final left = joined.toggledRsvp('Lidiya');
      expect(left.isJoined, isFalse);
      expect(left.memberNames, ['Rediet']);
    });
  });

  group('sessionDetailsProvider', () {
    test('mirrors account loading and error states', () {
      final loadingContainer = ProviderContainer(
        overrides: [
          profileAccountProvider.overrideWithValue(
            const AsyncLoading<AuthAccount?>(),
          ),
        ],
      );
      addTearDown(loadingContainer.dispose);
      expect(
        loadingContainer.read(sessionDetailsProvider(_baseSession.id)),
        isA<AsyncLoading<SessionDetailsState?>>(),
      );

      final error = StateError('Account load error');
      final errorContainer = ProviderContainer(
        overrides: [
          profileAccountProvider.overrideWithValue(
            AsyncError<AuthAccount?>(error, StackTrace.empty),
          ),
        ],
      );
      addTearDown(errorContainer.dispose);
      final errorState = errorContainer.read(
        sessionDetailsProvider(_baseSession.id),
      );
      expect(errorState.hasError, isTrue);
      expect(errorState.error, same(error));
    });

    test(
      'resolves missing and matching sessions and toggles RSVP without loading',
      () async {
        final container = ProviderContainer(
          overrides: [
            sessionsRepositoryProvider.overrideWithValue(
              _FakeSessionsRepository(const [_baseSession]),
            ),
          ],
        );
        addTearDown(container.dispose);

        expect(
          container.read(sessionDetailsProvider('missing')).valueOrNull,
          isNull,
        );

        final detailsSub = container.listen(
          sessionDetailsProvider(_baseSession.id),
          (_, _) {},
        );
        var sawLoading = false;
        container.listen(sessionDetailsProvider(_baseSession.id), (_, next) {
          if (next.isLoading) sawLoading = true;
        });

        final initial = detailsSub.read().requireValue!;
        expect(initial.isJoined, isFalse);
        expect(initial.canToggleRsvp, isTrue);
        expect(initial.attendees.single.isCurrentUser, isFalse);

        final expectedName = container.read(profileProvider).name;
        await container
            .read(sessionsProvider.notifier)
            .toggleRsvp(_baseSession.id);

        final afterJoin = detailsSub.read().requireValue!;
        expect(afterJoin.isJoined, isTrue);
        expect(afterJoin.attendees.first.name, expectedName);
        expect(afterJoin.attendees.first.isCurrentUser, isTrue);
        expect(sawLoading, isFalse);
      },
    );
  });
}

class _FakeSessionsRepository implements SessionsRepository {
  _FakeSessionsRepository(this._sessions);

  List<StudySession> _sessions;

  @override
  List<StudySession> read() => _sessions;

  @override
  Future<void> save(List<StudySession> value) async {
    _sessions = List.unmodifiable(value);
  }
}
