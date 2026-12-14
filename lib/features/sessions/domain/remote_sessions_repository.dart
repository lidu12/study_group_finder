import 'study_session.dart';

abstract interface class RemoteSessionsRepository {
  Stream<List<StudySession>> watchSessions({required String viewerUid});

  Stream<StudySession?> watchSession({
    required String sessionId,
    required String viewerUid,
  });

  Future<String> createSession({
    required StudySession draft,
    required DateTime startsAt,
    required DateTime endsAt,
    required String organizerUid,
  });

  Future<void> joinSession({
    required String sessionId,
    required String attendeeUid,
    required String attendeeName,
  });

  Future<void> leaveSession({
    required String sessionId,
    required String attendeeUid,
  });
}

final class SessionWriteException implements Exception {
  const SessionWriteException(this.message);

  final String message;

  @override
  String toString() => message;
}
