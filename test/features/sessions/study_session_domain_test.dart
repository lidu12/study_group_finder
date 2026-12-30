import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/core/storage/local_activity_storage.dart';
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

  group('parseSessionStart and upcoming filtering', () {
    test('parses 12-hour AM/PM, noon, midnight, and 24-hour times', () {
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '12:00 AM'),
        DateTime(2026, 12, 30, 0, 0),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '12:30 am'),
        DateTime(2026, 12, 30, 0, 30),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '12:00\u202FAM'),
        DateTime(2026, 12, 30, 0, 0),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '00:00'),
        DateTime(2026, 12, 30, 0, 0),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '12:00 PM'),
        DateTime(2026, 12, 30, 12, 0),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '12:45 p.m.'),
        DateTime(2026, 12, 30, 12, 45),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '12:00'),
        DateTime(2026, 12, 30, 12, 0),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '1:05 AM'),
        DateTime(2026, 12, 30, 1, 5),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '11:59 AM'),
        DateTime(2026, 12, 30, 11, 59),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '2:00PM'),
        DateTime(2026, 12, 30, 14, 0),
      );
      expect(
        parseSessionStart(date: '2026-12-30', startTime: '11:59 PM'),
        DateTime(2026, 12, 30, 23, 59),
      );
      expect(
        parseSessionStart(date: '2026-1-5', startTime: '14:00'),
        DateTime(2026, 1, 5, 14, 0),
      );
    });

    test('returns null safely for invalid date or time strings', () {
      const badCases = [
        ('', '10:00 AM'),
        ('2026-12-30', ''),
        ('not-a-date', '10:00 AM'),
        ('2026/12/30', '10:00 AM'),
        ('2026-02-29', '10:00 AM'),
        ('2026-02-30', '10:00 AM'),
        ('2026-13-01', '10:00 AM'),
        ('2026-12-30', 'TBD'),
        ('2026-12-30', '0:00 AM'),
        ('2026-12-30', '0:00 PM'),
        ('2026-12-30', '13:00 AM'),
        ('2026-12-30', '13:00 PM'),
        ('2026-12-30', '24:00'),
        ('2026-12-30', '10:60'),
        ('2026-12-30', '10:5 AM'),
      ];
      for (final (date, time) in badCases) {
        expect(
          parseSessionStart(date: date, startTime: time),
          isNull,
          reason: 'Expected null for date="$date" time="$time"',
        );
      }
    });

    test('filters upcoming sessions against noon and midnight boundaries', () {
      final pastMidnight = _baseSession.copyWith(
        id: 'past-midnight',
        date: '2026-12-30',
        startTime: '12:00 AM',
      );
      final exactNoon = _baseSession.copyWith(
        id: 'exact-noon',
        date: '2026-12-30',
        startTime: '12:00 PM',
      );
      final futureAfternoon = _baseSession.copyWith(
        id: 'future-pm',
        date: '2026-12-30',
        startTime: '12:01 PM',
      );
      final nextMidnight = _baseSession.copyWith(
        id: 'next-midnight',
        date: '2026-12-31',
        startTime: '12:00 AM',
      );
      final unparseable = _baseSession.copyWith(
        id: 'bad-date',
        date: 'invalid',
        startTime: 'TBD',
      );

      final nowAtNoon = DateTime(2026, 12, 30, 12, 0);
      final upcoming = filterUpcomingSessions([
        pastMidnight,
        exactNoon,
        futureAfternoon,
        nextMidnight,
        unparseable,
      ], now: nowAtNoon);

      expect(upcoming, [futureAfternoon, nextMidnight]);
    });

    test(
      'keeps existing saved sessions readable while filtering upcoming',
      () async {
        final previousPlatform = SharedPreferencesAsyncPlatform.instance;
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        addTearDown(() {
          SharedPreferencesAsyncPlatform.instance = previousPlatform;
        });

        final preferences = await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(),
        );
        await preferences.setString(
          'sessions.v1.guest',
          jsonEncode([
            {
              'id': 'saved_past',
              'courseCode': 'CS3101',
              'topic': 'Old Review',
              'date': '2026-11-20',
              'startTime': '14:00',
              'endTime': '16:00',
              'meetingPlace': 'Library',
              'organizerName': 'Lidiya',
              'memberNames': ['Lidiya'],
              'isJoined': true,
            },
            {
              'id': 'saved_future_noon',
              'courseCode': 'SEng3112',
              'topic': 'Noon Session',
              'date': '2026-12-31',
              'startTime': '12:00 PM',
              'endTime': '2:00 PM',
              'meetingPlace': 'Room 304',
              'organizerName': 'Ruth',
              'memberNames': ['Ruth'],
              'isJoined': false,
            },
          ]),
        );

        final container = ProviderContainer(
          overrides: [
            localActivityPreferencesProvider.overrideWithValue(preferences),
            sessionClockProvider.overrideWithValue(
              () => DateTime(2026, 12, 30, 14, 0),
            ),
          ],
        );
        addTearDown(container.dispose);

        final allSaved = container.read(sessionsProvider);
        expect(allSaved.map((s) => s.id), ['saved_past', 'saved_future_noon']);
        expect(
          container
              .read(sessionDetailsProvider('saved_past'))
              .valueOrNull
              ?.session
              .topic,
          'Old Review',
        );
        expect(
          container
              .read(upcomingSessionsProvider)
              .requireValue
              .map((s) => s.id),
          ['saved_future_noon'],
        );
      },
    );
  });

  group('SessionsController.publish start-time validation', () {
    test('rejects past and current start times and accepts future ones', () async {
      final repo = _FakeSessionsRepository(const []);
      final now = DateTime(2026, 12, 30, 12, 0);
      final controller = SessionsController(
        repo,
        () => 'Organizer',
        canSave: true,
        clock: () => now,
      );

      await expectLater(
        controller.publish(
          courseCode: 'CS3101',
          topic: 'Past session',
          start: DateTime(2026, 12, 30, 11, 59),
          meetingPlace: 'Library',
          formatTime: (_) => '11:59 AM',
          maxParticipants: 4,
        ),
        throwsA(isA<PastSessionStartException>()),
      );
      await expectLater(
        controller.publish(
          courseCode: 'CS3101',
          topic: 'Exact now session',
          start: now,
          meetingPlace: 'Library',
          formatTime: (_) => '12:00 PM',
          maxParticipants: 4,
        ),
        throwsA(isA<PastSessionStartException>()),
      );
      expect(repo.saveCount, 0);
      expect(controller.state, isEmpty);

      await controller.publish(
        courseCode: 'CS3101',
        topic: 'Future session',
        start: DateTime(2026, 12, 30, 12, 1),
        meetingPlace: 'Library',
        formatTime: (_) => '12:01 PM',
        maxParticipants: 4,
      );
      expect(repo.saveCount, 1);
      expect(controller.state.single.topic, 'Future session');
      expect(controller.state.single.date, '2026-12-30');
      expect(controller.state.single.startTime, '12:01 PM');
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
  int saveCount = 0;

  @override
  List<StudySession> read() => _sessions;

  @override
  Future<void> save(List<StudySession> value) async {
    saveCount++;
    _sessions = List.unmodifiable(value);
  }
}
