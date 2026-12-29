import 'study_group.dart';

abstract interface class GroupsRepository {
  List<StudyGroup> read();
  Future<void> save(List<StudyGroup> value);
}
