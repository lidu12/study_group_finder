import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/mock_data/mock_seeds.dart';
import '../../../core/storage/local_activity_storage.dart';
import '../domain/groups_repository.dart';
import '../domain/study_group.dart';

class LocalGroupsRepository implements GroupsRepository {
  LocalGroupsRepository(SharedPreferencesWithCache preferences, String account)
    : _storage = LocalActivityStorage<StudyGroup>(
        preferences: preferences,
        key: 'groups.v1.$account',
        initialValues: MockSeeds.studyGroups.map(StudyGroup.fromSeed),
        decode: StudyGroup.fromSeed,
        encode: (value) => {
          'id': value.id,
          'name': value.name,
          'courseCode': value.courseCode,
          'courseName': value.courseName,
          'description': value.description,
          'creatorName': value.creatorName,
          'memberCount': value.memberCount,
          'isMember': value.isMember,
        },
      );

  final LocalActivityStorage<StudyGroup> _storage;

  @override
  List<StudyGroup> read() => _storage.read();

  @override
  Future<void> save(List<StudyGroup> value) => _storage.save(value);
}
