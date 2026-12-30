import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/mock_data/mock_seeds.dart';
import '../domain/study_group.dart';
import 'course_filter_provider.dart';
import 'group_discovery_provider.dart';
import 'groups_provider.dart';

const creatableGroupCourses = [
  'SEng3112',
  'SEng3121',
  'CS3101',
  'SEng4131',
  'CS3202',
];

final _initialSeedMembership = {
  for (final seed in MockSeeds.studyGroups)
    seed['id'] as String: seed['isMember'] as bool,
};

final findGroupsSearchProvider =
    NotifierProvider.autoDispose<FindGroupsSearchController, String>(
      FindGroupsSearchController.new,
    );

class FindGroupsSearchController extends AutoDisposeNotifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;

  void clear() => state = '';
}

class FindGroupsState {
  const FindGroupsState({
    required this.courseFilter,
    required this.selectedCourse,
    required this.searchQuery,
    required this.groups,
  });

  final AsyncValue<String> courseFilter;
  final String selectedCourse;
  final String searchQuery;
  final AsyncValue<List<StudyGroup>> groups;

  bool get isFilterLoading => courseFilter.isLoading;
  bool get hasFilterError => courseFilter.hasError;
  bool get isFilterUnavailable =>
      !courseFilter.hasValue && courseFilter.hasError;
  bool get hasSearchQuery => searchQuery.isNotEmpty;
}

final findGroupsStateProvider = Provider.autoDispose<FindGroupsState>((ref) {
  final courseFilter = ref.watch(courseFilterProvider);
  final selectedCourse = courseFilter.valueOrNull ?? allCoursesFilter;
  final searchQuery = ref.watch(findGroupsSearchProvider);

  final discovery = courseFilter.hasValue
      ? ref.watch(discoveredGroupsProvider(selectedCourse))
      : const AsyncLoading<List<StudyGroup>>();
  final localGroups = ref.watch(groupsProvider);

  final groups = discovery.whenData(
    (remoteGroups) => mergeAndFilterGroups(
      localGroups: localGroups,
      remoteGroups: remoteGroups,
      selectedCourse: selectedCourse,
      searchQuery: searchQuery,
      allCourses: allCoursesFilter,
      initialMembership: _initialSeedMembership,
    ),
  );

  return FindGroupsState(
    courseFilter: courseFilter,
    selectedCourse: selectedCourse,
    searchQuery: searchQuery,
    groups: groups,
  );
});

final findGroupsControllerProvider =
    Provider.autoDispose<FindGroupsController>(FindGroupsController.new);

class FindGroupsController {
  FindGroupsController(this._ref);

  final Ref _ref;

  void setSearchQuery(String query) =>
      _ref.read(findGroupsSearchProvider.notifier).setQuery(query);

  void clearSearch() => _ref.read(findGroupsSearchProvider.notifier).clear();

  Future<void> selectCourse(String courseCode) =>
      _ref.read(courseFilterProvider.notifier).selectCourse(courseCode);

  void reloadFilter() => _ref.invalidate(courseFilterProvider);

  void retryDiscovery(String courseCode) =>
      _ref.invalidate(discoveredGroupsProvider(courseCode));

  Future<bool?> toggleMembership(StudyGroup group) => _ref
      .read(groupsProvider.notifier)
      .toggleMembership(group.id, discovered: group);

  Future<void> createGroup({
    required String name,
    required String courseCode,
    String description = '',
  }) => _ref
      .read(groupsProvider.notifier)
      .createGroup(name: name, courseCode: courseCode, description: description);
}
