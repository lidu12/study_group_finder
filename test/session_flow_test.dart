import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/sessions/presentation/sessions_provider.dart';
import 'package:study_group_finder/main.dart';

void main() {
  testWidgets('publishing a valid session shows it on Home', (tester) async {
    await _openApp(tester);

    const topic = 'Milestone 2 widget test session';
    const location = 'Campus Library Room 12';
    final publishButton = find.text('Publish Study Session');
    final topicField = find.byType(TextFormField).first;
    final locationField = find.byType(TextFormField).last;

    await _tapVisible(tester, find.text('Create Session'));
    expect(find.text('Create Study Session'), findsOneWidget);

    await _tapVisible(tester, publishButton);
    expect(find.text('Please enter a study topic or agenda'), findsOneWidget);
    expect(find.text('Create Study Session'), findsOneWidget);

    await tester.ensureVisible(topicField);
    await tester.enterText(topicField, topic);
    await tester.ensureVisible(locationField);
    await tester.enterText(locationField, location);

    await _tapVisible(tester, publishButton);

    expect(find.text('Upcoming Sessions'), findsOneWidget);
    expect(find.text('$topic (Joined)'), findsOneWidget);
    expect(find.text(location), findsOneWidget);
  });

  testWidgets('joining and leaving a session updates Details and Home', (
    tester,
  ) async {
    await _openApp(tester);

    const topic = 'CPU Scheduling Exam Preparation';
    final sessionOnHome = find.text(topic);
    final joinedSessionOnHome = find.text('$topic (Joined)');
    final joinButton = find.text('Join Study Session (RSVP)');
    final leaveButton = find.text('Leave Study Session');

    await _tapVisible(tester, sessionOnHome);
    expect(find.text('Session Details'), findsOneWidget);
    expect(find.text('2 Confirmed'), findsOneWidget);

    await _tapVisible(tester, joinButton);
    expect(leaveButton, findsOneWidget);
    expect(find.text('3 Confirmed'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(joinedSessionOnHome, findsOneWidget);

    await _tapVisible(tester, joinedSessionOnHome);
    await _tapVisible(tester, leaveButton);
    expect(joinButton, findsOneWidget);
    expect(find.text('2 Confirmed'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(sessionOnHome, findsOneWidget);
    expect(joinedSessionOnHome, findsNothing);
  });
}

Future<void> _openApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(800, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionClockProvider.overrideWithValue(() => DateTime(2026, 11, 1)),
      ],
      child: const StudyGroupFinderApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}
