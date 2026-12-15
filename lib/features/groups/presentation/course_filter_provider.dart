import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/shared_preferences_course_filter_repository.dart';
import '../domain/course_filter_repository.dart';

const allCoursesFilter = 'All';

const groupCourseFilters = [
  allCoursesFilter,
  'SEng3112',
  'SEng3121',
  'CS3101',
  'SEng4131',
];

final courseFilterRepositoryProvider = Provider<CourseFilterRepository>(
  (ref) => SharedPreferencesCourseFilterRepository(SharedPreferencesAsync()),
);

final courseFilterProvider =
    AsyncNotifierProvider<CourseFilterController, String>(
      CourseFilterController.new,
    );

class CourseFilterController extends AsyncNotifier<String> {
  @override
  Future<String> build() async {
    final repository = ref.watch(courseFilterRepositoryProvider);
    final savedCourse = await repository.loadSelectedCourse();

    if (savedCourse != null && groupCourseFilters.contains(savedCourse)) {
      return savedCourse;
    }
    return allCoursesFilter;
  }

  Future<void> selectCourse(String courseCode) async {
    if (state.isLoading || state.valueOrNull == courseCode) {
      return;
    }

    state = const AsyncLoading<String>();
    state = await AsyncValue.guard(() async {
      await ref
          .read(courseFilterRepositoryProvider)
          .saveSelectedCourse(courseCode);
      return courseCode;
    });
  }
}
