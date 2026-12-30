import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/profile/data/firestore_profile_repository.dart';
import 'package:study_group_finder/features/profile/domain/remote_profile_repository.dart';
import 'package:study_group_finder/features/profile/domain/student_profile.dart';
import 'package:study_group_finder/features/profile/presentation/profile_provider.dart';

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

  test('an edit fails until the student has a profile', () async {
    await expectLater(
      repository.updateProfile(firstUid, (_) => profile),
      throwsStateError,
    );
    expect(await repository.watchProfile(firstUid).first, isNull);

    await repository.createIfMissing(firstUid, profile);
    await repository.updateProfile(
      firstUid,
      (saved) => saved.copyWith(yearOfStudy: 4),
    );
    final saved = await repository
        .watchProfile(firstUid)
        .firstWhere((profile) => profile?.yearOfStudy == 4);
    expect(saved, profile.copyWith(yearOfStudy: 4));
  });

  test('profile completion ignores a form opened by another account', () async {
    final container = ProviderContainer(
      overrides: [
        profileAccountProvider.overrideWithValue(
          const AsyncData<AuthAccount?>(
            AuthAccount(uid: secondUid, email: 'student-b@example.test'),
          ),
        ),
        remoteProfileRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    container.listen(profileProvider, (_, _) {});
    await container.read(savedProfileProvider(secondUid).future);

    final profiles = firestore.collection('profiles');
    await container
        .read(profileProvider.notifier)
        .completeProfile(firstUid, profile);
    expect((await profiles.doc(firstUid).get()).exists, isFalse);
    expect((await profiles.doc(secondUid).get()).exists, isFalse);

    final secondProfile = profile.copyWith(email: 'student-b@example.test');
    await container
        .read(profileProvider.notifier)
        .completeProfile(secondUid, secondProfile);
    final saved = await profiles.doc(secondUid).get();
    expect(saved.data()?['email'], secondProfile.email);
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

  test('the profile provider follows the signed-in account', () async {
    final RemoteProfileRepository remote = repository;
    final secondProfile = profile.copyWith(
      name: 'Demo Student B',
      email: 'student-b@example.test',
      studentId: 'DEMO/002',
      enrolledCourseIds: {'course_02'},
    );
    await remote.createIfMissing(firstUid, profile);
    await remote.createIfMissing(secondUid, secondProfile);

    final accountProvider = StateProvider<AuthAccount>((ref) {
      return AuthAccount(uid: firstUid, email: profile.email);
    });
    final container = ProviderContainer(
      overrides: [
        profileAccountProvider.overrideWith(
          (ref) => AsyncData(ref.watch(accountProvider)),
        ),
        remoteProfileRepositoryProvider.overrideWithValue(remote),
      ],
    );
    addTearDown(container.dispose);
    final profileSubscription = container.listen(profileProvider, (_, _) {});
    await container.read(savedProfileProvider(firstUid).future);
    expect(profileSubscription.read(), profile);

    container.read(accountProvider.notifier).state = AuthAccount(
      uid: secondUid,
      email: secondProfile.email,
    );
    await container.read(savedProfileProvider(secondUid).future);
    expect(profileSubscription.read(), secondProfile);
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
