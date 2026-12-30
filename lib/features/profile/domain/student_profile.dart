import 'package:freezed_annotation/freezed_annotation.dart';

part 'student_profile.freezed.dart';

// Drafted with OpenAI Codex. Team review pending.
@freezed
abstract class StudentProfile with _$StudentProfile {
  const factory StudentProfile({
    required String name,
    required String email,
    required String department,
    required int yearOfStudy,
    String? studentId,
    required Set<String> enrolledCourseIds,
    required List<AvailabilitySlot> availability,
  }) = _StudentProfile;

  factory StudentProfile.fromSeed(Map<String, dynamic> seed) => StudentProfile(
    name: seed['name'] as String,
    email: seed['email'] as String,
    department: seed['department'] as String,
    yearOfStudy: seed['yearOfStudy'] as int,
    studentId: 'UGR/2799/16',
    enrolledCourseIds: Set<String>.from(seed['enrolledCourseIds'] as List),
    availability: (seed['availability'] as List)
        .cast<Map<String, dynamic>>()
        .map(AvailabilitySlot.fromSeed)
        .toList(),
  );
}

@freezed
abstract class AvailabilitySlot with _$AvailabilitySlot {
  const factory AvailabilitySlot({
    required String dayOfWeek,
    required String startTime,
    required String endTime,
  }) = _AvailabilitySlot;

  factory AvailabilitySlot.fromSeed(Map<String, dynamic> seed) =>
      AvailabilitySlot(
        dayOfWeek: seed['dayOfWeek'] as String,
        startTime: seed['startTime'] as String,
        endTime: seed['endTime'] as String,
      );
}

class CourseOption {
  const CourseOption({
    required this.id,
    required this.courseCode,
    required this.courseName,
  });

  factory CourseOption.fromSeed(Map<String, dynamic> seed) => CourseOption(
    id: seed['id'] as String,
    courseCode: seed['courseCode'] as String,
    courseName: seed['courseName'] as String,
  );

  final String id;
  final String courseCode;
  final String courseName;

  String get label => '$courseCode - $courseName';
}

abstract final class ProfileAvailabilityDomain {
  static const List<String> weekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const String defaultDay = 'Monday';
  static const int defaultStartHour = 14;
  static const int defaultStartMinute = 0;
  static const int defaultEndHour = 16;
  static const int defaultEndMinute = 0;
  static const int minStudyYear = 1;
  static const int maxStudyYear = 5;

  static String formatTime24(int hour, int minute) {
    final hourText = hour.toString().padLeft(2, '0');
    final minuteText = minute.toString().padLeft(2, '0');
    return '$hourText:$minuteText';
  }

  static AvailabilitySlot createSlot({
    required String dayOfWeek,
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
  }) {
    return AvailabilitySlot(
      dayOfWeek: dayOfWeek,
      startTime: formatTime24(startHour, startMinute),
      endTime: formatTime24(endHour, endMinute),
    );
  }

  static bool isValidStudyYear(int year) =>
      year >= minStudyYear && year <= maxStudyYear;
}
