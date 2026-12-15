abstract interface class CourseFilterRepository {
  Future<String?> loadSelectedCourse();
  Future<void> saveSelectedCourse(String courseCode);
}
