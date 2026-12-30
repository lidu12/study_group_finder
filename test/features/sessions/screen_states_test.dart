import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/groups/presentation/screens/home_screen.dart';
import 'package:study_group_finder/features/sessions/domain/study_session.dart';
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

void main() {
  testWidgets('Home shows loading while upcoming sessions load', (
    tester,
  ) async {
    final response = Completer<List<StudySession>>();
    await _pumpHome(tester, () => response.future);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete([_session]);
    await tester.pumpAndSettle();
    expect(find.text('${_session.topic} (Joined)'), findsOneWidget);
  });

  testWidgets('Home can retry a failed upcoming session load', (tester) async {
    var shouldFail = true;
    await _pumpHome(tester, () async {
      if (shouldFail) throw StateError('Test session load failure');
      return [_session];
    });
    await tester.pumpAndSettle();

    expect(find.text('Could not load upcoming sessions.'), findsOneWidget);
    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('${_session.topic} (Joined)'), findsOneWidget);
    expect(find.text('Could not load upcoming sessions.'), findsNothing);
  });

  testWidgets('Home shows an empty upcoming sessions message', (tester) async {
    await _pumpHome(tester, () async => []);
    await tester.pumpAndSettle();

    expect(find.text('No upcoming study sessions yet.'), findsOneWidget);
  });

  testWidgets('Session Details shows loading while session data loads', (
    tester,
  ) async {
    final response = Completer<List<StudySession>>();
    await _pumpDetails(tester, () => response.future);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete([_session]);
    await tester.pumpAndSettle();
    expect(find.text(_session.topic), findsOneWidget);
  });

  testWidgets('Session Details can retry a failed session load', (
    tester,
  ) async {
    var shouldFail = true;
    await _pumpDetails(tester, () async {
      if (shouldFail) throw StateError('Test session load failure');
      return [_session];
    });
    await tester.pumpAndSettle();

    expect(find.text('Could not load session details.'), findsOneWidget);
    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text(_session.topic), findsOneWidget);
    expect(find.text('Could not load session details.'), findsNothing);
  });

  testWidgets('Session Details shows an empty message for a missing session', (
    tester,
  ) async {
    await _pumpDetails(tester, () async => []);
    await tester.pumpAndSettle();

    expect(find.text('Session not found'), findsOneWidget);
  });
}

Future<void> _pumpHome(
  WidgetTester tester,
  Future<List<StudySession>> Function() load,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sessionsAsyncProvider.overrideWith((ref) => load())],
      child: const MaterialApp(home: HomeScreen()),
    ),
  );
  await tester.pump();
}

Future<void> _pumpDetails(
  WidgetTester tester,
  Future<List<StudySession>> Function() load,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sessionsAsyncProvider.overrideWith((ref) => load())],
      child: const MaterialApp(
        home: SessionDetailsScreen(sessionId: _sessionId),
      ),
    ),
  );
  await tester.pump();
}
