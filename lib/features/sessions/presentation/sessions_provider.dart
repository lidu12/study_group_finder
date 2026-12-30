import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_activity_storage.dart';
import '../../profile/presentation/profile_provider.dart';
import '../data/in_memory_sessions_repository.dart';
import '../data/local_sessions_repository.dart';
import '../domain/study_session.dart';
import '../domain/sessions_repository.dart';

final sessionsRepositoryProvider = Provider<SessionsRepository>((ref) {
  final preferences = ref.watch(localActivityPreferencesProvider);
  final auth = ref.watch(profileAccountProvider);
  if (preferences == null || auth.isLoading || auth.hasError) {
    return InMemorySessionsRepository();
  }
  final uid = auth.valueOrNull?.uid;
  return LocalSessionsRepository(
    preferences,
    uid == null ? 'guest' : 'user.$uid',
  );
});

final sessionClockProvider = Provider<SessionClock>((ref) => DateTime.now);

final sessionsProvider =
    StateNotifierProvider<SessionsController, List<StudySession>>((ref) {
      final account = ref.watch(profileAccountProvider);
      return SessionsController(
        ref.watch(sessionsRepositoryProvider),
        () => ref.read(profileProvider).name,
        canSave: !account.isLoading && !account.hasError,
        clock: ref.watch(sessionClockProvider),
      );
    });

final sessionsAsyncProvider = Provider<AsyncValue<List<StudySession>>>((ref) {
  final account = ref.watch(profileAccountProvider);
  if (account.isLoading) return const AsyncLoading<List<StudySession>>();
  if (account.hasError) {
    return AsyncError<List<StudySession>>(
      account.error!,
      account.stackTrace ?? StackTrace.empty,
    );
  }
  return AsyncData(ref.watch(sessionsProvider));
});

final upcomingSessionsProvider = Provider<AsyncValue<List<StudySession>>>((ref) {
  final now = ref.watch(sessionClockProvider)();
  return ref
      .watch(sessionsAsyncProvider)
      .whenData((sessions) => filterUpcomingSessions(sessions, now: now));
});

class SessionDetailsState {
  const SessionDetailsState({required this.session, required this.attendees});

  final StudySession session;
  final List<SessionAttendee> attendees;

  bool get isJoined => session.isJoined;
  bool get canToggleRsvp => session.canToggleRsvp;
}

final sessionDetailsProvider = Provider.autoDispose
    .family<AsyncValue<SessionDetailsState?>, String>((ref, sessionId) {
      final currentUserName = ref.watch(
        profileProvider.select((profile) => profile.name),
      );
      return ref.watch(sessionsAsyncProvider).whenData((sessions) {
        final session = sessions
            .where((item) => item.id == sessionId)
            .firstOrNull;
        if (session == null) return null;
        return SessionDetailsState(
          session: session,
          attendees: session.attendeesFor(currentUserName),
        );
      });
    });

// Drafted with OpenAI Codex. Team review pending.
class SessionsController extends StateNotifier<List<StudySession>> {
  SessionsController(
    this._repository,
    this._organizerName, {
    required this._canSave,
    SessionClock? clock,
  }) : _clock = clock ?? DateTime.now,
       super(_repository.read());

  final SessionsRepository _repository;

  final bool _canSave;
  final String Function() _organizerName;
  final SessionClock _clock;
  final _writes = LocalWriteQueue();

  Future<void> _save(List<StudySession> value) async {
    if (!_canSave) {
      throw StateError(
        'Wait for your account to finish loading before saving.',
      );
    }
    await _repository.save(value);
    if (mounted) state = _repository.read();
  }

  Future<void> add(StudySession session) =>
      _writes.run(() => _save([session, ..._repository.read()]));

  Future<void> publish({
    required String courseCode,
    required String topic,
    required DateTime start,
    required String meetingPlace,
    required String Function(DateTime time) formatTime,
    required int maxParticipants,
    double? latitude,
    double? longitude,
  }) async {
    validateFutureSessionStart(start, now: _clock());
    final organizerName = _organizerName();
    final date =
        '${start.year}-'
        '${start.month.toString().padLeft(2, '0')}-'
        '${start.day.toString().padLeft(2, '0')}';
    return add(
      StudySession(
        id: 'sess_${DateTime.now().microsecondsSinceEpoch}',
        courseCode: courseCode,
        topic: topic.trim(),
        date: date,
        startTime: formatTime(start),
        endTime: formatTime(start.add(const Duration(hours: 2))),
        meetingPlace: meetingPlace.trim(),
        organizerName: organizerName,
        memberNames: [organizerName],
        isJoined: true,
        latitude: latitude,
        longitude: longitude,
        maxParticipants: maxParticipants,
      ),
    );
  }

  Future<bool?> toggleRsvp(String id, [String? attendeeName]) {
    return _writes.run(() async {
      final sessions = _repository.read();
      final session = sessions.where((item) => item.id == id).firstOrNull;
      if (session == null) return null;
      final updated = session.toggledRsvp(attendeeName ?? _organizerName());
      if (updated == session) return null;
      await _save([
        for (final item in sessions)
          if (item.id == id) updated else item,
      ]);
      return updated.isJoined;
    });
  }
}
