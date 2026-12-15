import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/profile/data/firestore_profile_repository.dart';
import 'package:study_group_finder/features/profile/domain/student_profile.dart';

void main() {
  const firstUid = 'demo-student-a';
  const secondUid = 'demo-student-b';

  const slot = AvailabilitySlot(
    dayOfWeek: 'Monday',
    startTime: '14:00',
    endTime: '16:00',
  );

  const profile = StudentProfile(
    name: 'Demo Student A',
    email: 'student-a@example.com',
    studentId: 'DEMO/001',
    department: 'Software Engineering',
    yearOfStudy: 3,
    enrolledCourseIds: {'course_01'},
    availability: [slot],
  );

  late FakeFirebaseFirestore firestore;
  late FirestoreProfileRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreProfileRepository(firestore);
  });

  test('a student without a document has no saved profile', () async {
    expect(await repository.watchProfile(firstUid).first, isNull);
  });

  test('a new repository reads the saved profile and availability', () async {
    await repository.createIfMissing(firstUid, profile);

    final reopened = FirestoreProfileRepository(firestore);

    expect(
      await reopened
          .watchProfile(firstUid)
          .firstWhere((saved) => saved != null),
      profile,
    );

    expect(await reopened.watchProfile(secondUid).first, isNull);
  });

  test('creating a profile twice does not overwrite the first one', () async {
    await repository.createIfMissing(firstUid, profile);

    await repository.createIfMissing(
      firstUid,
      profile.copyWith(name: 'Different Name'),
    );

    expect(
      await repository
          .watchProfile(firstUid)
          .firstWhere((saved) => saved != null),
      profile,
    );
  });

  test('editing courses keeps the other saved fields', () async {
    await repository.createIfMissing(firstUid, profile);

    await repository.updateProfile(
      firstUid,
      (current) => current.copyWith(
        enrolledCourseIds: {...current.enrolledCourseIds, 'course_02'},
      ),
    );

    final saved = await repository
        .watchProfile(firstUid)
        .firstWhere(
          (profile) => profile?.enrolledCourseIds.contains('course_02') == true,
        );

    expect(saved!.enrolledCourseIds, {'course_01', 'course_02'});
    expect(saved.name, profile.name);
    expect(saved.availability, [slot]);
  });
}
