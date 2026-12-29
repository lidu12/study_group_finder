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

final sessionsProvider =
    StateNotifierProvider<SessionsController, List<StudySession>>((ref) {
      final account = ref.watch(profileAccountProvider);
      return SessionsController(
        ref.watch(sessionsRepositoryProvider),
        canSave: !account.isLoading && !account.hasError,
      );
    });

// Drafted with OpenAI Codex. Team review pending.
class SessionsController extends StateNotifier<List<StudySession>> {
  SessionsController(this._repository, {required this._canSave})
    : super(_repository.read());

  final SessionsRepository _repository;

  final bool _canSave;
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

  Future<bool?> toggleRsvp(String id, String attendeeName) {
    return _writes.run(() async {
      final sessions = _repository.read();
      final session = sessions.where((item) => item.id == id).firstOrNull;
      if (session == null) return null;
      final updated = _toggle(session, attendeeName);
      if (updated == session) return null;
      await _save([
        for (final item in sessions)
          if (item.id == id) updated else item,
      ]);
      return updated.isJoined;
    });
  }

  StudySession _toggle(StudySession session, String attendeeName) {
    final names = [...session.memberNames];
    // The demo attendee occupies the first slot when joined.
    if (session.isJoined) {
      if (names.isNotEmpty) names.removeAt(0);
    } else {
      if (session.maxParticipants case final limit?
          when names.length >= limit) {
        return session;
      }
      names.insert(0, attendeeName);
    }
    return session.copyWith(isJoined: !session.isJoined, memberNames: names);
  }
}
