import 'package:shared_preferences/shared_preferences.dart';

import '../domain/course_filter_repository.dart';

class SharedPreferencesCourseFilterRepository
    implements CourseFilterRepository {
  SharedPreferencesCourseFilterRepository(this._preferences);

  static const _key = 'find_groups.selected_course';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> loadSelectedCourse() => _preferences.getString(_key);

  @override
  Future<void> saveSelectedCourse(String courseCode) =>
      _preferences.setString(_key, courseCode);
}
