import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/auth/presentation/auth_provider.dart';
import 'package:study_group_finder/features/groups/domain/group_discovery_repository.dart';
import 'package:study_group_finder/features/groups/domain/study_group.dart';
import 'package:study_group_finder/features/groups/presentation/group_discovery_provider.dart';
import 'package:study_group_finder/features/groups/presentation/screens/find_groups_screen.dart';
import 'package:study_group_finder/features/profile/domain/remote_profile_repository.dart';
import 'package:study_group_finder/features/profile/domain/student_profile.dart';
import 'package:study_group_finder/features/profile/presentation/profile_provider.dart';
import 'package:study_group_finder/features/profile/presentation/screens/profile_courses_screen.dart';

const group = StudyGroup(
  id: 'test-group',
  name: 'Course practice group',
  courseCode: 'CS3101',
  courseName: 'Operating Systems',
  description: 'Practice scheduling problems.',
  creatorName: 'Demo Organizer',
  memberCount: 2,
  isMember: false,
);

const account = AuthAccount(uid: 'screen-test', email: 'student@example.test');
const profile = StudentProfile(
  name: 'Screen Test Student',
  email: 'student@example.test',
  department: 'Software Engineering',
  yearOfStudy: 3,
  enrolledCourseIds: {},
  availability: [],
);

void main() {
  setUp(() {
    final platform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = platform);
  });

  testWidgets('Find Groups shows loading and then the returned groups', (
    tester,
  ) async {
    final response = Completer<List<StudyGroup>>();
    await _openGroups(tester, _GroupRepository(() => response.future));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(group.name), findsNothing);

    response.complete([group]);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(group.name), findsOneWidget);
  });

  testWidgets('Find Groups shows its empty message', (tester) async {
    await _openGroups(tester, _GroupRepository(() async => []));
    await tester.pumpAndSettle();
    expect(
      find.text('No study groups found matching your search.'),
      findsOneWidget,
    );
  });

  testWidgets('Find Groups shows a service failure and Retry loads data', (
    tester,
  ) async {
    var shouldFail = true;
    await _openGroups(
      tester,
      _GroupRepository(() async {
        if (shouldFail) throw StateError('Test API temporarily unavailable');
        return [group];
      }),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load study groups.'), findsOneWidget);
    expect(find.text(group.name), findsNothing);
    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(group.name), findsOneWidget);
    expect(find.text('Could not load study groups.'), findsNothing);
  });

  testWidgets('group search changes between matching and empty results', (
    tester,
  ) async {
    await _openGroups(tester, _GroupRepository(() async => [group]));
    await tester.pumpAndSettle();
    final search = find.byType(TextField);

    await tester.enterText(search, 'no such group');
    await tester.pumpAndSettle();
    expect(find.text(group.name), findsNothing);
    expect(find.textContaining('No study groups found'), findsOneWidget);

    await tester.enterText(search, 'PRACTICE');
    await tester.pumpAndSettle();
    expect(find.text(group.name), findsOneWidget);
    expect(find.textContaining('No study groups found'), findsNothing);
  });

  testWidgets('Profile can retry an authentication stream error', (
    tester,
  ) async {
    var shouldFail = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) {
            return shouldFail
                ? Stream<AuthAccount?>.error(StateError('Test auth failure'))
                : Stream<AuthAccount?>.value(null);
          }),
          profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
        ],
        child: const MaterialApp(home: ProfileCoursesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final retry = find.text('Could not check sign-in. Retry');
    expect(retry, findsOneWidget);

    shouldFail = false;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.text('Sign in to view your profile.'), findsOneWidget);
    expect(retry, findsNothing);
  });

  testWidgets('Profile shows loading and then the saved student', (
    tester,
  ) async {
    final records = StreamController<StudentProfile?>();
    addTearDown(() => unawaited(records.close()));
    await _openProfile(tester, records.stream);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    records.add(profile);
    await tester.pumpAndSettle();
    expect(find.text(profile.name), findsOneWidget);
    expect(find.text('Enrolled Courses'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
    'Profile prompts signed-in students to complete a missing profile',
    (tester) async {
      await _openProfile(tester, Stream<StudentProfile?>.value(null));
      await tester.pumpAndSettle();
      expect(find.text('Complete profile'), findsOneWidget);
    },
  );

  testWidgets('Profile offers Retry when the saved profile cannot load', (
    tester,
  ) async {
    final repository = _ProfileRepository(
      () => Stream<StudentProfile?>.error(StateError('Test Firestore failure')),
    );
    await _pumpProfile(tester, repository);
    await tester.pumpAndSettle();

    final retry = find.text('Could not load your profile. Retry');
    expect(retry, findsOneWidget);
    repository.read = () => Stream<StudentProfile?>.value(profile);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.text(profile.name), findsOneWidget);
    expect(retry, findsNothing);
  });
}

Future<void> _openGroups(
  WidgetTester tester,
  GroupDiscoveryRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        groupDiscoveryRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(home: FindGroupsScreen()),
    ),
  );
  await tester.pump();
}

Future<void> _openProfile(
  WidgetTester tester,
  Stream<StudentProfile?> records,
) => _pumpProfile(tester, _ProfileRepository(() => records));

Future<void> _pumpProfile(
  WidgetTester tester,
  RemoteProfileRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authProvider.overrideWith((ref) => Stream<AuthAccount?>.value(account)),
        profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
        remoteProfileRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(home: ProfileCoursesScreen()),
    ),
  );
  await tester.pump();
}

class _GroupRepository implements GroupDiscoveryRepository {
  _GroupRepository(this.read);

  final Future<List<StudyGroup>> Function() read;

  @override
  Future<List<StudyGroup>> findGroups({String? courseCode}) => read();
}

class _ProfileRepository extends Fake implements RemoteProfileRepository {
  _ProfileRepository(this.read);

  Stream<StudentProfile?> Function() read;

  @override
  Stream<StudentProfile?> watchProfile(String uid) => read();
}
