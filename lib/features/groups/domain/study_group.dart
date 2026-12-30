import 'package:freezed_annotation/freezed_annotation.dart';

part 'study_group.freezed.dart';

// Drafted with OpenAI Codex. Team review pending.
@freezed
abstract class StudyGroup with _$StudyGroup {
  const factory StudyGroup({
    required String id,
    required String name,
    required String courseCode,
    required String courseName,
    required String description,
    required String creatorName,
    required int memberCount,
    required bool isMember,
  }) = _StudyGroup;

  factory StudyGroup.fromSeed(Map<String, dynamic> seed) => StudyGroup(
    id: seed['id'] as String,
    name: seed['name'] as String,
    courseCode: seed['courseCode'] as String,
    courseName: seed['courseName'] as String,
    description: seed['description'] as String,
    creatorName: seed['creatorName'] as String,
    memberCount: seed['memberCount'] as int,
    isMember: seed['isMember'] as bool,
  );
}

extension StudyGroupDomain on StudyGroup {
  static const String localIdPrefix = 'local_grp_';

  bool get isLocal => id.startsWith(localIdPrefix);

  bool matchesCourse(String courseCode, {String allCourses = 'All'}) =>
      courseCode == allCourses || this.courseCode == courseCode;

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return name.toLowerCase().contains(normalized) ||
        courseCode.toLowerCase().contains(normalized) ||
        description.toLowerCase().contains(normalized);
  }

  StudyGroup applyLocalMembership(
    StudyGroup? localGroup, {
    Map<String, bool> initialMembership = const {},
  }) {
    if (localGroup == null) return this;
    final initialMember = initialMembership[id] ?? isMember;
    final change = (localGroup.isMember ? 1 : 0) - (initialMember ? 1 : 0);
    return copyWith(
      isMember: localGroup.isMember,
      memberCount: memberCount + change,
    );
  }

  StudyGroup toggledMembership({StudyGroup? discovered}) {
    final nextIsMember = !isMember;
    return (discovered ?? this).copyWith(
      isMember: nextIsMember,
      memberCount: memberCount + (nextIsMember ? 1 : -1),
    );
  }
}

List<StudyGroup> mergeAndFilterGroups({
  required List<StudyGroup> localGroups,
  required List<StudyGroup> remoteGroups,
  required String selectedCourse,
  required String searchQuery,
  String allCourses = 'All',
  Map<String, bool> initialMembership = const {},
}) {
  final localById = {for (final group in localGroups) group.id: group};
  final visible = [
    for (final group in localGroups)
      if (group.isLocal &&
          group.matchesCourse(selectedCourse, allCourses: allCourses))
        group,
    for (final group in remoteGroups)
      group.applyLocalMembership(
        localById[group.id],
        initialMembership: initialMembership,
      ),
  ];
  return [
    for (final group in visible)
      if (group.matchesQuery(searchQuery)) group,
  ];
}
