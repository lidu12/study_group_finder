import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/mock_data/mock_seeds.dart';
import '../../../core/storage/local_activity_storage.dart';
import '../domain/sessions_repository.dart';
import '../domain/study_session.dart';

class LocalSessionsRepository implements SessionsRepository {
  LocalSessionsRepository(
    SharedPreferencesWithCache preferences,
    String account,
  ) : _storage = LocalActivityStorage<StudySession>(
        preferences: preferences,
        key: 'sessions.v1.$account',
        initialValues: MockSeeds.studySessions.map(StudySession.fromSeed),
        decode: StudySession.fromSeed,
        encode: (value) => {
          'id': value.id,
          'courseCode': value.courseCode,
          'topic': value.topic,
          'date': value.date,
          'startTime': value.startTime,
          'endTime': value.endTime,
          'meetingPlace': value.meetingPlace,
          'organizerName': value.organizerName,
          'memberNames': value.memberNames,
          'isJoined': value.isJoined,
          'latitude': value.latitude,
          'longitude': value.longitude,
          'maxParticipants': value.maxParticipants,
        },
      );

  final LocalActivityStorage<StudySession> _storage;

  @override
  List<StudySession> read() => _storage.read();

  @override
  Future<void> save(List<StudySession> value) => _storage.save(value);
}
