import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/sessions/data/session_location_service.dart';
import 'package:study_group_finder/features/sessions/domain/sessions_repository.dart';
import 'package:study_group_finder/features/sessions/domain/study_session.dart';
import 'package:study_group_finder/features/sessions/presentation/create_session_controller.dart';
import 'package:study_group_finder/features/sessions/presentation/sessions_provider.dart';

void main() {
  test('SessionFormDefaults validates inputs and clamps bounds', () {
    final now = DateTime(2026, 12, 30, 10, 30);
    expect(SessionFormDefaults.initialDate(now), DateTime(2027, 1, 1));

    final clampedBounds = SessionFormDefaults.datePickerBounds(
      now: now,
      selectedDate: DateTime(2026, 12, 20),
    );
    expect(clampedBounds.firstDate, DateTime(2026, 12, 30));
    expect(clampedBounds.initialDate, DateTime(2026, 12, 30));
    expect(clampedBounds.lastDate, DateTime(2027, 2, 28));

    expect(SessionFormDefaults.incrementParticipants(15), 15);
    expect(SessionFormDefaults.incrementParticipants(5), 6);
    expect(SessionFormDefaults.decrementParticipants(2), 2);
    expect(SessionFormDefaults.decrementParticipants(5), 4);

    expect(
      SessionFormDefaults.validateTopic('  '),
      'Please enter a study topic or agenda',
    );
    expect(SessionFormDefaults.validateTopic('Graphs'), isNull);
    expect(
      SessionFormDefaults.validateMeetingPlace(''),
      'Please specify a campus meeting location',
    );
    expect(SessionFormDefaults.validateMeetingPlace('Room 201'), isNull);

    expect(
      SessionFormDefaults.resolveMeetingPlaceAfterAttach('  '),
      SessionFormDefaults.deviceLocationLabel,
    );
    expect(
      SessionFormDefaults.resolveMeetingPlaceAfterAttach('Library'),
      isNull,
    );
    expect(
      SessionFormDefaults.shouldClearMeetingPlaceOnRemove(
        SessionFormDefaults.deviceLocationLabel,
      ),
      isTrue,
    );
    expect(
      SessionFormDefaults.shouldClearMeetingPlaceOnRemove('Library'),
      isFalse,
    );
  });

  test('CreateSessionController manages fields, location, and publish', () async {
    final fixedNow = DateTime(2026, 12, 30, 10, 0);
    final repo = _FakeSessionsRepository();
    final locationService = _FakeLocationService(
      const (latitude: 9.0331, longitude: 38.7501),
    );

    final container = ProviderContainer(
      overrides: [
        sessionClockProvider.overrideWithValue(() => fixedNow),
        sessionsRepositoryProvider.overrideWithValue(repo),
        sessionLocationServiceProvider.overrideWithValue(locationService),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(createSessionControllerProvider.notifier);
    var state = container.read(createSessionControllerProvider);
    expect(state.selectedCourse, SessionFormDefaults.defaultCourseCode);
    expect(state.selectedDate, DateTime(2027, 1, 1));
    expect(state.maxParticipants, SessionFormDefaults.defaultParticipants);

    controller.setCourse('CS3101');
    controller.setDate(DateTime(2027, 1, 3, 18, 0));
    controller.setTime(hour: 15, minute: 30);
    controller.incrementParticipants();
    state = container.read(createSessionControllerProvider);
    expect(state.selectedCourse, 'CS3101');
    expect(state.selectedDate, DateTime(2027, 1, 3));
    expect(state.selectedHour, 15);
    expect(state.selectedMinute, 30);
    expect(state.maxParticipants, 6);

    final attachedPlace = await controller.attachDeviceLocation(
      currentMeetingPlace: '',
    );
    expect(attachedPlace, SessionFormDefaults.deviceLocationLabel);
    expect(
      container.read(createSessionControllerProvider).attachedLocation,
      const (latitude: 9.0331, longitude: 38.7501),
    );

    expect(
      controller.removeLocation(
        currentMeetingPlace: SessionFormDefaults.deviceLocationLabel,
      ),
      isTrue,
    );
    expect(
      container.read(createSessionControllerProvider).attachedLocation,
      isNull,
    );

    await controller.publish(
      topic: 'Concurrency Lab',
      meetingPlace: 'Science Library',
      formatTime: (_) => '3:30 PM',
    );
    expect(repo.savedSessions, hasLength(1));
    expect(repo.savedSessions.single.courseCode, 'CS3101');
    expect(repo.savedSessions.single.topic, 'Concurrency Lab');
    expect(repo.savedSessions.single.maxParticipants, 6);
  });

  test('CreateSessionController rejects past start times and recovers busy flag', () async {
    final fixedNow = DateTime(2026, 12, 30, 14, 0);
    final repo = _FakeSessionsRepository();
    final locationService = _FailingLocationService();

    final container = ProviderContainer(
      overrides: [
        sessionClockProvider.overrideWithValue(() => fixedNow),
        sessionsRepositoryProvider.overrideWithValue(repo),
        sessionLocationServiceProvider.overrideWithValue(locationService),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(createSessionControllerProvider.notifier);

    await expectLater(
      controller.attachDeviceLocation(currentMeetingPlace: ''),
      throwsA(isA<SessionLocationFailure>()),
    );
    expect(container.read(createSessionControllerProvider).busy, isFalse);

    controller.setDate(DateTime(2026, 12, 30));
    controller.setTime(hour: 13, minute: 0);
    await expectLater(
      controller.publish(
        topic: 'Past Session',
        meetingPlace: 'Lab',
        formatTime: (_) => '1:00 PM',
      ),
      throwsA(isA<PastSessionStartException>()),
    );
    expect(container.read(createSessionControllerProvider).busy, isFalse);
    expect(repo.savedSessions, isEmpty);
  });
}

class _FakeSessionsRepository implements SessionsRepository {
  List<StudySession> savedSessions = const [];

  @override
  List<StudySession> read() => savedSessions;

  @override
  Future<void> save(List<StudySession> value) async {
    savedSessions = List.unmodifiable(value);
  }
}

class _FakeLocationService implements SessionLocationService {
  _FakeLocationService(this.coordinates);

  final SessionCoordinates coordinates;

  @override
  Future<SessionCoordinates> currentLocation() async => coordinates;
}

class _FailingLocationService implements SessionLocationService {
  @override
  Future<SessionCoordinates> currentLocation() async {
    throw const SessionLocationFailure('Location unavailable');
  }
}
