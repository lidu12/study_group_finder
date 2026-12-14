import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/groups/data/study_group_dto.dart';

void main() {
  test('converts an API group into a StudyGroup', () {
    final group = StudyGroupDto.fromJson({
      'id': 'grp_001',
      'name': 'Flutter & Dart Pioneers',
      'courseCode': 'SEng3112',
      'courseName': 'Mobile Application Development',
      'description': 'Work together on Flutter labs.',
      'creatorName': 'Demo Organizer',
      'memberCount': 4,
    }).toDomain();

    expect(group.id, 'grp_001');
    expect(group.name, 'Flutter & Dart Pioneers');
    expect(group.courseCode, 'SEng3112');
    expect(group.courseName, 'Mobile Application Development');
    expect(group.description, 'Work together on Flutter labs.');
    expect(group.creatorName, 'Demo Organizer');
    expect(group.memberCount, 4);
    expect(group.isMember, isFalse);
  });

  test('rejects a response with missing required fields', () {
    expect(
      () => StudyGroupDto.fromJson({'id': 'grp_001'}),
      throwsFormatException,
    );
  });
}
