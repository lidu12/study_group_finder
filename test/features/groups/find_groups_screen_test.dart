import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/features/groups/domain/group_discovery_repository.dart';
import 'package:study_group_finder/features/groups/domain/groups_repository.dart';
import 'package:study_group_finder/features/groups/domain/study_group.dart';
import 'package:study_group_finder/features/groups/presentation/group_discovery_provider.dart';
import 'package:study_group_finder/features/groups/presentation/groups_provider.dart';
import 'package:study_group_finder/features/groups/presentation/screens/find_groups_screen.dart';

const _remoteGroup = StudyGroup(
  id: 'remote_grp_1',
  name: 'Algorithm Practice',
  courseCode: 'CS3101',
  courseName: 'Operating Systems',
  description: 'Weekly problem solving.',
  creatorName: 'Rediet',
  memberCount: 2,
  isMember: false,
);

void main() {
  setUp(() {
    final previousPlatform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() {
      SharedPreferencesAsyncPlatform.instance = previousPlatform;
    });
  });

  testWidgets(
    'FindGroupsScreen shows a validation message when group name is blank',
    (tester) async {
      final groupsRepository = _InMemoryGroups(const []);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            groupDiscoveryRepositoryProvider.overrideWithValue(
              _StubDiscoveryRepository(const [_remoteGroup]),
            ),
            groupsRepositoryProvider.overrideWithValue(groupsRepository),
          ],
          child: const MaterialApp(home: FindGroupsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Create Group'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Create Study Group'), findsOneWidget);
      expect(find.text('Please enter a group name'), findsOneWidget);
      expect(groupsRepository.saveCalls, 0);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Group Name'),
        '   ',
      );
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Create Study Group'), findsOneWidget);
      expect(find.text('Please enter a group name'), findsOneWidget);
      expect(groupsRepository.saveCalls, 0);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Group Name'),
        'Flutter Builders',
      );
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(find.text('Create Study Group'), findsNothing);
      expect(find.text('Flutter Builders'), findsOneWidget);
      expect(find.text('Study group created successfully!'), findsOneWidget);
      expect(groupsRepository.saveCalls, 1);
    },
  );

  testWidgets('FindGroupsScreen joins and leaves a group and clears search', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          groupDiscoveryRepositoryProvider.overrideWithValue(
            _StubDiscoveryRepository(const [_remoteGroup]),
          ),
          groupsRepositoryProvider.overrideWithValue(
            _InMemoryGroups(const []),
          ),
        ],
        child: const MaterialApp(home: FindGroupsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Join Group'));
    await tester.pumpAndSettle();
    expect(find.text('Leave Group'), findsOneWidget);
    expect(find.text('3 members'), findsOneWidget);

    await tester.tap(find.text('Leave Group'));
    await tester.pumpAndSettle();
    expect(find.text('Join Group'), findsOneWidget);
    expect(find.text('2 members'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'no-match');
    await tester.pumpAndSettle();
    expect(find.text(_remoteGroup.name), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text(_remoteGroup.name), findsOneWidget);
  });
}

class _StubDiscoveryRepository implements GroupDiscoveryRepository {
  _StubDiscoveryRepository(this._groups);

  final List<StudyGroup> _groups;

  @override
  Future<List<StudyGroup>> findGroups({String? courseCode}) async => _groups;
}

class _InMemoryGroups implements GroupsRepository {
  _InMemoryGroups(this._groups);

  List<StudyGroup> _groups;
  int saveCalls = 0;

  @override
  List<StudyGroup> read() => _groups;

  @override
  Future<void> save(List<StudyGroup> value) async {
    saveCalls++;
    _groups = List.unmodifiable(value);
  }
}
