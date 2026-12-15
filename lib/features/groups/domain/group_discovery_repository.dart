import 'study_group.dart';

abstract interface class GroupDiscoveryRepository {
  Future<List<StudyGroup>> findGroups({String? courseCode});
}

final class GroupDiscoveryException implements Exception {
  const GroupDiscoveryException(this.message);

  final String message;

  @override
  String toString() => message;
}
