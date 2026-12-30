import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/auth/presentation/auth_provider.dart';
import 'package:study_group_finder/features/groups/domain/groups_repository.dart';
import 'package:study_group_finder/features/groups/domain/study_group.dart';
import 'package:study_group_finder/features/groups/presentation/groups_provider.dart';
import 'package:study_group_finder/features/groups/presentation/screens/home_screen.dart';
import 'package:study_group_finder/features/profile/presentation/profile_provider.dart';
import 'package:study_group_finder/features/sessions/domain/sessions_repository.dart';
import 'package:study_group_finder/features/sessions/domain/study_session.dart';
import 'package:study_group_finder/features/sessions/presentation/screens/create_session_screen.dart';
import 'package:study_group_finder/features/sessions/presentation/screens/session_details_screen.dart';
import 'package:study_group_finder/features/sessions/presentation/sessions_provider.dart';

const _sessionId = 'screen-state-session';
const _session = StudySession(
  id: _sessionId,
  courseCode: 'CS101',
  topic: 'Test session',
  date: '2099-01-01',
  startTime: '10:00 AM',
  endTime: '12:00 PM',
  meetingPlace: 'Library',
  organizerName: 'Test Student',
  memberNames: ['Test Student'],
  isJoined: true,
);

const _memberGroup = StudyGroup(
  id: 'member-group',
  name: 'Joined Study Group',
  courseCode: 'CS101',
  courseName: 'Intro to CS',
  description: 'A group the student has joined.',
  creatorName: 'Test Student',
  memberCount: 4,
  isMember: true,
);

const _otherGroup = StudyGroup(
  id: 'other-group',
  name: 'Other Study Group',
  courseCode: 'CS101',
  courseName: 'Intro to CS',
  description: 'A group the student has not joined.',
  creatorName: 'Another Student',
  memberCount: 3,
  isMember: false,
);

void main() {
  test(
    'sessionsAsyncProvider mirrors account loading and error states',
    () async {
      final loadingContainer = ProviderContainer(
        overrides: [
          profileAccountProvider.overrideWithValue(
            const AsyncLoading<AuthAccount?>(),
          ),
          sessionsRepositoryProvider.overrideWithValue(
            _SessionsRepository([_session]),
          ),
        ],
      );
      addTearDown(loadingContainer.dispose);
      expect(
        loadingContainer.read(sessionsAsyncProvider),
        isA<AsyncLoading<List<StudySession>>>(),
      );

      final error = StateError('Test auth failure');
      final errorContainer = ProviderContainer(
        overrides: [
          profileAccountProvider.overrideWithValue(
            AsyncError<AuthAccount?>(error, StackTrace.empty),
          ),
          sessionsRepositoryProvider.overrideWithValue(
            _SessionsRepository([_session]),
          ),
        ],
      );
      addTearDown(errorContainer.dispose);
      final errorState = errorContainer.read(sessionsAsyncProvider);
      expect(errorState.isLoading, isFalse);
      expect(errorState.hasError, isTrue);
      expect(errorState.error, same(error));

      final dataContainer = ProviderContainer(
        overrides: [
          profileAccountProvider.overrideWithValue(
            const AsyncData<AuthAccount?>(null),
          ),
          sessionsRepositoryProvider.overrideWithValue(
            _SessionsRepository([_session]),
          ),
        ],
      );
      addTearDown(dataContainer.dispose);
      final dataState = dataContainer.read(sessionsAsyncProvider);
      expect(dataState.isLoading, isFalse);
      expect(dataState.hasError, isFalse);
      expect(dataState.value, [_session]);
    },
  );

  testWidgets('Home shows loading while study groups and sessions load', (
    tester,
  ) async {
    final accounts = StreamController<AuthAccount?>();
    addTearDown(() => unawaited(accounts.close()));
    await _pumpHome(tester, [
      authProvider.overrideWith((ref) => accounts.stream),
      profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
      groupsRepositoryProvider.overrideWithValue(
        _GroupsRepository(const [_memberGroup]),
      ),
      sessionsRepositoryProvider.overrideWithValue(
        _SessionsRepository([_session]),
      ),
    ]);

    expect(find.byType(CircularProgressIndicator), findsNWidgets(2));

    accounts.add(null);
    await tester.pumpAndSettle();
    expect(find.text(_memberGroup.name), findsOneWidget);
    expect(find.text('${_session.topic} (Joined)'), findsOneWidget);
  });

  testWidgets('Home can retry failed study group and session loads', (
    tester,
  ) async {
    var shouldFail = true;
    StreamController<AuthAccount?>? retryStream;
    addTearDown(() => unawaited(retryStream?.close()));

    await _pumpHome(tester, [
      authProvider.overrideWith((ref) {
        if (shouldFail) {
          return Stream<AuthAccount?>.error(
            StateError('Test session load failure'),
          );
        }
        retryStream = StreamController<AuthAccount?>();
        return retryStream!.stream;
      }),
      profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
      groupsRepositoryProvider.overrideWithValue(
        _GroupsRepository(const [_memberGroup]),
      ),
      sessionsRepositoryProvider.overrideWithValue(
        _SessionsRepository([_session]),
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Could not load your study groups.'), findsOneWidget);
    expect(find.text('Could not load upcoming sessions.'), findsOneWidget);
    shouldFail = false;
    await tester.tap(find.text('Retry').first);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNWidgets(2));

    retryStream!.add(null);
    await tester.pumpAndSettle();

    expect(find.text(_memberGroup.name), findsOneWidget);
    expect(find.text('${_session.topic} (Joined)'), findsOneWidget);
    expect(find.text('Could not load your study groups.'), findsNothing);
    expect(find.text('Could not load upcoming sessions.'), findsNothing);
  });

  testWidgets('Home shows an empty upcoming sessions message', (tester) async {
    await _pumpHome(tester, [
      sessionsRepositoryProvider.overrideWithValue(
        _SessionsRepository(const []),
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('No upcoming study sessions yet.'), findsOneWidget);
  });

  testWidgets(
    'Home shows an empty message under My Study Groups when none are joined',
    (tester) async {
      await _pumpHome(tester, [
        groupsRepositoryProvider.overrideWithValue(
          _GroupsRepository(const [_otherGroup]),
        ),
        sessionsRepositoryProvider.overrideWithValue(
          _SessionsRepository([_session]),
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('My Study Groups'), findsOneWidget);
      expect(find.text('No study groups joined yet.'), findsOneWidget);
    },
  );

  testWidgets('Session Details shows loading while session data loads', (
    tester,
  ) async {
    final accounts = StreamController<AuthAccount?>();
    addTearDown(() => unawaited(accounts.close()));
    await _pumpDetails(tester, [
      authProvider.overrideWith((ref) => accounts.stream),
      profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
      sessionsRepositoryProvider.overrideWithValue(
        _SessionsRepository([_session]),
      ),
    ]);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    accounts.add(null);
    await tester.pumpAndSettle();
    expect(find.text(_session.topic), findsOneWidget);
  });

  testWidgets('Session Details can retry a failed session load', (
    tester,
  ) async {
    var shouldFail = true;
    StreamController<AuthAccount?>? retryStream;
    addTearDown(() => unawaited(retryStream?.close()));

    await _pumpDetails(tester, [
      authProvider.overrideWith((ref) {
        if (shouldFail) {
          return Stream<AuthAccount?>.error(
            StateError('Test session load failure'),
          );
        }
        retryStream = StreamController<AuthAccount?>();
        return retryStream!.stream;
      }),
      profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
      sessionsRepositoryProvider.overrideWithValue(
        _SessionsRepository([_session]),
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Could not load session details.'), findsOneWidget);
    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    retryStream!.add(null);
    await tester.pumpAndSettle();

    expect(find.text(_session.topic), findsOneWidget);
    expect(find.text('Could not load session details.'), findsNothing);
  });

  testWidgets('Session Details shows an empty message for a missing session', (
    tester,
  ) async {
    await _pumpDetails(tester, [
      sessionsRepositoryProvider.overrideWithValue(
        _SessionsRepository(const []),
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Session not found'), findsOneWidget);
  });

  testWidgets(
    'joining and leaving a session on Session Details does not show a loading spinner',
    (tester) async {
      final initial = _session.copyWith(
        isJoined: false,
        memberNames: const ['Organizer'],
      );
      var pendingSave = Completer<void>();
      final repository = _SessionsRepository(
        [initial],
        onSave: () => pendingSave.future,
      );

      await _pumpDetails(tester, [
        sessionsRepositoryProvider.overrideWithValue(repository),
      ]);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(SessionDetailsScreen)),
      );
      var sawLoading = false;
      container.listen<AsyncValue<List<StudySession>>>(sessionsAsyncProvider, (
        _,
        next,
      ) {
        if (next.isLoading) sawLoading = true;
      });

      await tester.tap(find.text('Join Study Session (RSVP)'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);

      pendingSave.complete();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Leave Study Session'), findsOneWidget);

      pendingSave = Completer<void>();
      await tester.tap(find.text('Leave Study Session'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);

      pendingSave.complete();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Join Study Session (RSVP)'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(sawLoading, isFalse);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );

  testWidgets(
    'Home does not show a loading spinner when joining or leaving a session',
    (tester) async {
      final initial = _session.copyWith(
        isJoined: false,
        memberNames: const ['Organizer'],
      );
      var pendingSave = Completer<void>();
      final repository = _SessionsRepository(
        [initial],
        onSave: () => pendingSave.future,
      );

      await _pumpHome(tester, [
        sessionsRepositoryProvider.overrideWithValue(repository),
      ]);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScreen)),
      );
      var sawLoading = false;
      container.listen<AsyncValue<List<StudySession>>>(sessionsAsyncProvider, (
        _,
        next,
      ) {
        if (next.isLoading) sawLoading = true;
      });

      final joinFuture = container
          .read(sessionsProvider.notifier)
          .toggleRsvp(_sessionId, 'Test Student');
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);

      pendingSave.complete();
      await joinFuture;
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('${_session.topic} (Joined)'), findsOneWidget);

      pendingSave = Completer<void>();
      final leaveFuture = container
          .read(sessionsProvider.notifier)
          .toggleRsvp(_sessionId, 'Test Student');
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);

      pendingSave.complete();
      await leaveFuture;
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(_session.topic), findsOneWidget);
      expect(sawLoading, isFalse);
    },
  );

  testWidgets('Session Details disables Join when full and keeps Leave enabled', (
    tester,
  ) async {
    final fullNotJoined = _session.copyWith(
      isJoined: false,
      memberNames: const ['Organizer', 'Classmate'],
      maxParticipants: 2,
    );
    await _pumpDetails(tester, [
      sessionsRepositoryProvider.overrideWithValue(
        _SessionsRepository([fullNotJoined]),
      ),
    ]);
    await tester.pumpAndSettle();

    final joinButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Join Study Session (RSVP)'),
    );
    expect(joinButton.onPressed, isNull);

    final fullAndJoined = fullNotJoined.copyWith(isJoined: true);
    await _pumpDetails(tester, [
      sessionsRepositoryProvider.overrideWithValue(
        _SessionsRepository([fullAndJoined]),
      ),
    ]);
    await tester.pumpAndSettle();

    final leaveButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Leave Study Session'),
    );
    expect(leaveButton.onPressed, isNotNull);
  });

  testWidgets(
    'Home shows only future sessions under Upcoming Sessions and in the count',
    (tester) async {
      final pastMorning = _session.copyWith(
        id: 'past-am',
        topic: 'Past morning session',
        date: '2026-12-30',
        startTime: '11:59 AM',
      );
      final currentNoon = _session.copyWith(
        id: 'current-noon',
        topic: 'Current noon session',
        date: '2026-12-30',
        startTime: '12:00 PM',
      );
      final futureAfternoon = _session.copyWith(
        id: 'future-pm',
        topic: 'Future afternoon session',
        date: '2026-12-30',
        startTime: '12:01 PM',
      );
      final futureMidnight = _session.copyWith(
        id: 'future-midnight',
        topic: 'Future midnight session',
        date: '2026-12-31',
        startTime: '12:00 AM',
      );

      await _pumpHome(tester, [
        sessionClockProvider.overrideWithValue(
          () => DateTime(2026, 12, 30, 12, 0),
        ),
        sessionsRepositoryProvider.overrideWithValue(
          _SessionsRepository([
            pastMorning,
            currentNoon,
            futureAfternoon,
            futureMidnight,
          ]),
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('2 Scheduled'), findsOneWidget);
      expect(find.text('${futureAfternoon.topic} (Joined)'), findsOneWidget);
      expect(find.text('${futureMidnight.topic} (Joined)'), findsOneWidget);
      expect(find.textContaining(pastMorning.topic), findsNothing);
      expect(find.textContaining(currentNoon.topic), findsNothing);
    },
  );

  testWidgets('CreateSessionScreen rejects a past start time without saving', (
    tester,
  ) async {
    var saved = false;
    final repository = _SessionsRepository(
      const [],
      onSave: () async => saved = true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionClockProvider.overrideWithValue(
            () => DateTime(2026, 12, 10, 15, 0),
          ),
          sessionsRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(home: CreateSessionScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'Past time session',
    );
    await tester.tap(find.text('2026-12-12'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final publishButton = find.text('Publish Study Session');
    await tester.ensureVisible(publishButton);
    await tester.tap(publishButton);
    await tester.pumpAndSettle();

    expect(find.text('Start time must be in the future.'), findsOneWidget);
    expect(find.text('Create Study Session'), findsOneWidget);
    expect(saved, isFalse);
  });
}

Future<void> _pumpHome(WidgetTester tester, List<Override> overrides) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: const MaterialApp(home: HomeScreen()),
    ),
  );
  await tester.pump();
}

Future<void> _pumpDetails(WidgetTester tester, List<Override> overrides) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: const MaterialApp(
        home: SessionDetailsScreen(sessionId: _sessionId),
      ),
    ),
  );
  await tester.pump();
}

class _SessionsRepository implements SessionsRepository {
  _SessionsRepository(this._sessions, {this.onSave});

  List<StudySession> _sessions;
  final Future<void> Function()? onSave;

  @override
  List<StudySession> read() => _sessions;

  @override
  Future<void> save(List<StudySession> value) async {
    await onSave?.call();
    _sessions = List.unmodifiable(value);
  }
}

class _GroupsRepository implements GroupsRepository {
  _GroupsRepository(this._groups);

  List<StudyGroup> _groups;

  @override
  List<StudyGroup> read() => _groups;

  @override
  Future<void> save(List<StudyGroup> value) async {
    _groups = List.unmodifiable(value);
  }
}
