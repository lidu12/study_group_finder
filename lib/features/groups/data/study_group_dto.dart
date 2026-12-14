import '../domain/study_group.dart';

final class StudyGroupDto {
  const StudyGroupDto._({
    required this.id,
    required this.name,
    required this.courseCode,
    required this.courseName,
    required this.description,
    required this.creatorName,
    required this.memberCount,
  });

  final String id;
  final String name;
  final String courseCode;
  final String courseName;
  final String description;
  final String creatorName;
  final int memberCount;

  factory StudyGroupDto.fromJson(Object? json) {
    if (json
        case {
          'id': final String id,
          'name': final String name,
          'courseCode': final String courseCode,
          'courseName': final String courseName,
          'description': final String description,
          'creatorName': final String creatorName,
          'memberCount': final int memberCount,
        }
        when memberCount >= 0) {
      return StudyGroupDto._(
        id: id,
        name: name,
        courseCode: courseCode,
        courseName: courseName,
        description: description,
        creatorName: creatorName,
        memberCount: memberCount,
      );
    }

    throw const FormatException('Invalid study group response.');
  }

  StudyGroup toDomain() {
    return StudyGroup(
      id: id,
      name: name,
      courseCode: courseCode,
      courseName: courseName,
      description: description,
      creatorName: creatorName,
      memberCount: memberCount,
      isMember: false,
    );
  }
}
