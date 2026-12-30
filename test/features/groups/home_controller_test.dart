import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/auth/presentation/auth_provider.dart';
import 'package:study_group_finder/features/groups/domain/groups_repository.dart';
import 'package:study_group_finder/features/groups/domain/study_group.dart';
import 'package:study_group_finder/features/groups/presentation/groups_provider.dart';
import 'package:study_group_finder/features/groups/presentation/home_controller.dart';
import 'package:study_group_finder/features/profile/domain/student_profile.dart';
import 'package:study_group_finder/features/profile/presentation/profile_provider.dart';

const _memberGroup = StudyGroup(
  id: 'grp_member',
  name: 'Joined Group',
  courseCode: 'SEng3112',
  courseName: 'Mobile Apps',
  description: 'Joined study group',
  creatorName: 'Lidiya',
  memberCount: 3,
  isMember: true,
);

const _otherGroup = StudyGroup(
  id: 'grp_other',
  name: 'Unjoined Group',
  courseCode: 'CS3101',
  courseName: 'OS',
  description: 'Other group',
  creatorName: 'Rediet',
  memberCount: 2,
  isMember: false,
);

void main() {
  test('buildHomeGreeting formats guest and signed-in greetings', () {
    const profile = StudentProfile(
      name: 'Test Student',
      email: 'test@example.test',
      department: 'Software Engineering',
      yearOfStudy: 4,
      enrolledCourseIds: {},
      availability: [],
    );

    expect(
      buildHomeGreeting(account: null, profile: profile),
      'Welcome, Guest!',
    );
    expect(
      buildHomeGreeting(
        account: const AuthAccount(uid: 'u1', email: 'test@example.test'),
        profile: profile,
      ),
      'Welcome back, Test Student!',
    );
  });

  test('myStudyGroupsProvider returns only joined groups', () async {
    final container = ProviderContainer(
      overrides: [
        groupsRepositoryProvider.overrideWithValue(
          _FakeGroupsRepository(const [_memberGroup, _otherGroup]),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(myStudyGroupsProvider), [_memberGroup]);

    await container
        .read(groupsProvider.notifier)
        .toggleMembership(_otherGroup.id);
    expect(
      container.read(myStudyGroupsProvider).map((g) => g.id),
      [_memberGroup.id, _otherGroup.id],
    );
  });

  test(
    'homeStateProvider and HomeController retry auth failures cleanly',
    () async {
      var shouldFail = true;
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith((ref) {
            return shouldFail
                ? Stream<AuthAccount?>.error(StateError('Auth error'))
                : Stream<AuthAccount?>.value(null);
          }),
          profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
          groupsRepositoryProvider.overrideWithValue(
            _FakeGroupsRepository(const [_memberGroup, _otherGroup]),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(homeStateProvider, (_, _) {});

      await Future<void>.delayed(Duration.zero);
      final failedState = container.read(homeStateProvider);
      expect(failedState.greeting, 'Welcome, Guest!');
      expect(failedState.myGroups, [_memberGroup]);
      expect(failedState.upcomingSessions.hasError, isTrue);

      shouldFail = false;
      container.read(homeControllerProvider).retrySessions();
      await container.read(authProvider.future);

      final recoveredState = container.read(homeStateProvider);
      expect(recoveredState.upcomingSessions.hasValue, isTrue);
      expect(recoveredState.upcomingSessions.hasError, isFalse);
    },
  );
}

class _FakeGroupsRepository implements GroupsRepository {
  _FakeGroupsRepository(this._groups);

  List<StudyGroup> _groups;

  @override
  List<StudyGroup> read() => _groups;

  @override
  Future<void> save(List<StudyGroup> value) async {
    _groups = List.unmodifiable(value);
  }
}
