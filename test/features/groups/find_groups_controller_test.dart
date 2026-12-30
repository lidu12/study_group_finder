import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/features/groups/domain/group_discovery_repository.dart';
import 'package:study_group_finder/features/groups/domain/groups_repository.dart';
import 'package:study_group_finder/features/groups/domain/study_group.dart';
import 'package:study_group_finder/features/groups/presentation/course_filter_provider.dart';
import 'package:study_group_finder/features/groups/presentation/find_groups_controller.dart';
import 'package:study_group_finder/features/groups/presentation/group_discovery_provider.dart';
import 'package:study_group_finder/features/groups/presentation/groups_provider.dart';

const _osGroup = StudyGroup(
  id: 'grp_003',
  name: 'OS Kernel Explorers',
  courseCode: 'CS3101',
  courseName: 'Operating Systems',
  description: 'Reviewing scheduling algorithms.',
  creatorName: 'Rediet Assefa',
  memberCount: 3,
  isMember: false,
);

const _flutterGroup = StudyGroup(
  id: 'grp_001',
  name: 'Flutter & Dart Pioneers',
  courseCode: 'SEng3112',
  courseName: 'Mobile Application Development',
  description: 'Flutter lab collaboration.',
  creatorName: 'Lidiya Aramde',
  memberCount: 4,
  isMember: true,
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

  group('StudyGroup domain helpers', () {
    test('matchesCourse matches All and exact course codes', () {
      expect(_osGroup.matchesCourse('All'), isTrue);
      expect(_osGroup.matchesCourse('CS3101'), isTrue);
      expect(_osGroup.matchesCourse('SEng3112'), isFalse);
    });

    test('matchesQuery checks name, courseCode, and description', () {
      expect(_osGroup.matchesQuery('   '), isTrue);
      expect(_osGroup.matchesQuery('kernel'), isTrue);
      expect(_osGroup.matchesQuery('cs3101'), isTrue);
      expect(_osGroup.matchesQuery('SCHEDULING'), isTrue);
      expect(_osGroup.matchesQuery('databases'), isFalse);
    });

    test('applyLocalMembership adjusts count relative to initial seed', () {
      final joinedOs = _osGroup.copyWith(isMember: true, memberCount: 4);
      expect(
        _osGroup.applyLocalMembership(
          joinedOs,
          initialMembership: const {'grp_003': false},
        ),
        _osGroup.copyWith(isMember: true, memberCount: 4),
      );

      final leftFlutter = _flutterGroup.copyWith(
        isMember: false,
        memberCount: 3,
      );
      expect(
        _flutterGroup.applyLocalMembership(
          leftFlutter,
          initialMembership: const {'grp_001': true},
        ),
        _flutterGroup.copyWith(isMember: false, memberCount: 3),
      );

      expect(_osGroup.applyLocalMembership(null), _osGroup);
    });

    test('toggledMembership flips membership and memberCount', () {
      final joined = _osGroup.toggledMembership();
      expect(joined.isMember, isTrue);
      expect(joined.memberCount, 4);

      final left = joined.toggledMembership();
      expect(left.isMember, isFalse);
      expect(left.memberCount, 3);
    });

    test('mergeAndFilterGroups combines local groups and remote matches', () {
      const createdOs = StudyGroup(
        id: 'local_grp_1',
        name: 'Local OS Review',
        courseCode: 'CS3101',
        courseName: 'AAU Course',
        description: 'Local scheduling group',
        creatorName: 'Student',
        memberCount: 1,
        isMember: true,
      );
      const createdAi = StudyGroup(
        id: 'local_grp_2',
        name: 'Local AI Study',
        courseCode: 'SEng4131',
        courseName: 'AAU Course',
        description: 'Local AI group',
        creatorName: 'Student',
        memberCount: 1,
        isMember: true,
      );

      final result = mergeAndFilterGroups(
        localGroups: [
          createdOs,
          createdAi,
          _osGroup.copyWith(isMember: true, memberCount: 4),
        ],
        remoteGroups: [_osGroup, _flutterGroup],
        selectedCourse: 'CS3101',
        searchQuery: 'scheduling',
        initialMembership: const {'grp_003': false, 'grp_001': true},
      );

      expect(result, [
        createdOs,
        _osGroup.copyWith(isMember: true, memberCount: 4),
      ]);
    });
  });

  group('GroupsController.createGroup and FindGroupsController', () {
    test('createGroup validates name and sets defaults', () async {
      final repository = _FakeGroupsRepository(const []);
      final controller = GroupsController(
        repository,
        canSave: true,
        creatorName: () => 'Test Creator',
      );

      expect(
        () => controller.createGroup(name: '   ', courseCode: 'CS3101'),
        throwsArgumentError,
      );

      await controller.createGroup(
        name: '  Systems Study  ',
        courseCode: 'CS3101',
        description: '   ',
      );

      final created = controller.state.single;
      expect(created.id.startsWith(StudyGroupDomain.localIdPrefix), isTrue);
      expect(created.name, 'Systems Study');
      expect(created.courseCode, 'CS3101');
      expect(created.courseName, 'Addis Ababa University Course');
      expect(
        created.description,
        'Collaborative student study group for CS3101.',
      );
      expect(created.creatorName, 'Test Creator');
      expect(created.memberCount, 1);
      expect(created.isMember, isTrue);
    });

    test('findGroupsStateProvider merges, filters, and retries', () async {
      var failDiscovery = true;
      final discoveryRepo = _FakeDiscoveryRepository((courseCode) async {
        if (failDiscovery) {
          throw const GroupDiscoveryException('Temporary failure');
        }
        return [
          if (courseCode == null || courseCode == 'CS3101') _osGroup,
          if (courseCode == null || courseCode == 'SEng3112') _flutterGroup,
        ];
      });
      final groupsRepo = _FakeGroupsRepository(const [_osGroup, _flutterGroup]);

      final container = ProviderContainer(
        overrides: [
          groupDiscoveryRepositoryProvider.overrideWithValue(discoveryRepo),
          groupsRepositoryProvider.overrideWithValue(groupsRepo),
        ],
      );
      addTearDown(container.dispose);
      container.listen(findGroupsStateProvider, (_, _) {});

      await container.read(courseFilterProvider.future);
      try {
        await container.read(discoveredGroupsProvider('All').future);
      } catch (_) {}

      expect(container.read(findGroupsStateProvider).groups.hasError, isTrue);

      failDiscovery = false;
      final controller = container.read(findGroupsControllerProvider);
      controller.retryDiscovery('All');
      await container.read(discoveredGroupsProvider('All').future);

      expect(
        container.read(findGroupsStateProvider).groups.valueOrNull,
        [_osGroup, _flutterGroup],
      );

      controller.setSearchQuery('kernel');
      expect(
        container.read(findGroupsStateProvider).groups.valueOrNull,
        [_osGroup],
      );
      expect(container.read(findGroupsStateProvider).hasSearchQuery, isTrue);

      controller.clearSearch();
      expect(container.read(findGroupsStateProvider).hasSearchQuery, isFalse);

      await controller.createGroup(
        name: 'Compiler Club',
        courseCode: 'CS3101',
        description: 'Weekly compiler lab',
      );
      await controller.selectCourse('CS3101');
      await container.read(discoveredGroupsProvider('CS3101').future);

      final csGroups =
          container.read(findGroupsStateProvider).groups.valueOrNull!;
      expect(csGroups.map((g) => g.name), [
        'Compiler Club',
        'OS Kernel Explorers',
      ]);

      await controller.toggleMembership(_osGroup);
      final updatedOs = container
          .read(findGroupsStateProvider)
          .groups
          .valueOrNull!
          .last;
      expect(updatedOs.isMember, isTrue);
      expect(updatedOs.memberCount, 4);
    });
  });
}

class _FakeDiscoveryRepository implements GroupDiscoveryRepository {
  _FakeDiscoveryRepository(this._find);

  final Future<List<StudyGroup>> Function(String? courseCode) _find;

  @override
  Future<List<StudyGroup>> findGroups({String? courseCode}) =>
      _find(courseCode);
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
