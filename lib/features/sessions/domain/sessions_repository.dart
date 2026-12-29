import 'study_session.dart';

abstract interface class SessionsRepository {
  List<StudySession> read();
  Future<void> save(List<StudySession> value);
}
