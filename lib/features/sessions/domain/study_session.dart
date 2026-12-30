import 'package:freezed_annotation/freezed_annotation.dart';

part 'study_session.freezed.dart';

// Drafted with OpenAI Codex. Team review pending.
@freezed
abstract class StudySession with _$StudySession {
  const factory StudySession({
    required String id,
    required String courseCode,
    required String topic,
    required String date,
    required String startTime,
    required String endTime,
    required String meetingPlace,
    required String organizerName,
    required List<String> memberNames,
    required bool isJoined,
    double? latitude,
    double? longitude,
    int? maxParticipants,
  }) = _StudySession;

  factory StudySession.fromSeed(Map<String, dynamic> seed) => StudySession(
    id: seed['id'] as String,
    courseCode: seed['courseCode'] as String,
    topic: seed['topic'] as String,
    date: seed['date'] as String,
    startTime: seed['startTime'] as String,
    endTime: seed['endTime'] as String,
    meetingPlace: seed['meetingPlace'] as String,
    organizerName: seed['organizerName'] as String,
    memberNames: List<String>.from(seed['memberNames'] as List),
    isJoined: seed['isJoined'] as bool,
    latitude: seed['latitude'] as double?,
    longitude: seed['longitude'] as double?,
    maxParticipants: seed['maxParticipants'] as int?,
  );
}

typedef SessionClock = DateTime Function();

class PastSessionStartException implements Exception {
  const PastSessionStartException([
    this.message = 'Start time must be in the future.',
  ]);

  final String message;

  @override
  String toString() => message;
}

final RegExp _datePattern = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');
final RegExp _timePattern = RegExp(
  r'^(\d{1,2}):(\d{2})(?:\s*([AaPp])\.?[Mm]\.?)?$',
);

DateTime _wallClock(DateTime value) {
  if (!value.isUtc) return value;
  return DateTime(
    value.year,
    value.month,
    value.day,
    value.hour,
    value.minute,
    value.second,
    value.millisecond,
    value.microsecond,
  );
}

DateTime? parseSessionStart({
  required String date,
  required String startTime,
}) {
  final dateMatch = _datePattern.firstMatch(date.trim());
  if (dateMatch == null) return null;

  final year = int.tryParse(dateMatch.group(1)!);
  final month = int.tryParse(dateMatch.group(2)!);
  final day = int.tryParse(dateMatch.group(3)!);
  if (year == null || month == null || day == null) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;

  final normalizedTime = startTime
      .replaceAll(RegExp(r'[\s\u00A0\u202F]+'), ' ')
      .trim();
  final timeMatch = _timePattern.firstMatch(normalizedTime);
  if (timeMatch == null) return null;

  final rawHour = int.tryParse(timeMatch.group(1)!);
  final minute = int.tryParse(timeMatch.group(2)!);
  final meridiem = timeMatch.group(3)?.toUpperCase();
  if (rawHour == null || minute == null || minute < 0 || minute > 59) {
    return null;
  }

  final int hour24;
  if (meridiem == null) {
    if (rawHour < 0 || rawHour > 23) return null;
    hour24 = rawHour;
  } else {
    if (rawHour < 1 || rawHour > 12) return null;
    hour24 = switch (meridiem) {
      'A' => rawHour == 12 ? 0 : rawHour,
      'P' => rawHour == 12 ? 12 : rawHour + 12,
      _ => rawHour,
    };
  }

  final parsed = DateTime(year, month, day, hour24, minute);
  if (parsed.year != year || parsed.month != month || parsed.day != day) {
    return null;
  }
  return parsed;
}

bool isFutureSessionStart(DateTime start, DateTime now) {
  return _wallClock(start).isAfter(_wallClock(now));
}

void validateFutureSessionStart(DateTime start, {required DateTime now}) {
  if (!isFutureSessionStart(start, now)) {
    throw const PastSessionStartException();
  }
}

List<StudySession> filterUpcomingSessions(
  Iterable<StudySession> sessions, {
  required DateTime now,
}) {
  return [
    for (final session in sessions)
      if (session.isUpcomingAt(now)) session,
  ];
}

class SessionAttendee {
  const SessionAttendee({required this.name, required this.isCurrentUser});

  final String name;
  final bool isCurrentUser;
}

extension StudySessionDomain on StudySession {
  DateTime? get startDateTime =>
      parseSessionStart(date: date, startTime: startTime);

  bool isUpcomingAt(DateTime now) {
    final start = startDateTime;
    return start != null && isFutureSessionStart(start, now);
  }

  bool get isFull {
    final limit = maxParticipants;
    return limit != null && memberNames.length >= limit;
  }

  bool get canToggleRsvp => isJoined || !isFull;

  List<SessionAttendee> attendeesFor(String currentUserName) {
    return List<SessionAttendee>.generate(memberNames.length, (index) {
      // The current user occupies the first slot when joined.
      final isCurrentUser = isJoined && index == 0;
      return SessionAttendee(
        name: isCurrentUser ? currentUserName : memberNames[index],
        isCurrentUser: isCurrentUser,
      );
    }, growable: false);
  }

  StudySession toggledRsvp(String attendeeName) {
    final names = [...memberNames];
    if (isJoined) {
      if (names.isNotEmpty) names.removeAt(0);
    } else {
      if (isFull) return this;
      names.insert(0, attendeeName);
    }
    return copyWith(isJoined: !isJoined, memberNames: names);
  }
}

class SessionCourseOption {
  const SessionCourseOption({required this.courseCode, required this.label});

  final String courseCode;
  final String label;
}

abstract final class SessionFormDefaults {
  static const String defaultCourseCode = 'SEng3112';
  static const String defaultMeetingPlace =
      'AAU 4 Kilo Campus Library, Study Hall';
  static const String deviceLocationLabel = 'Device location';
  static const int defaultStartHour = 14;
  static const int defaultStartMinute = 0;
  static const int defaultLeadDays = 2;
  static const int maxScheduleDays = 60;
  static const int defaultParticipants = 5;
  static const int minParticipants = 2;
  static const int maxParticipants = 15;

  static const List<SessionCourseOption> courseOptions = [
    SessionCourseOption(
      courseCode: 'SEng3112',
      label: 'SEng3112 - Mobile Applications',
    ),
    SessionCourseOption(
      courseCode: 'SEng3121',
      label: 'SEng3121 - Software Architecture',
    ),
    SessionCourseOption(
      courseCode: 'CS3101',
      label: 'CS3101 - Operating Systems',
    ),
    SessionCourseOption(
      courseCode: 'SEng4131',
      label: 'SEng4131 - Artificial Intelligence',
    ),
  ];

  static DateTime initialDate(DateTime now) {
    final target = now.add(const Duration(days: defaultLeadDays));
    return DateTime(target.year, target.month, target.day);
  }

  static ({DateTime firstDate, DateTime lastDate, DateTime initialDate})
  datePickerBounds({required DateTime now, required DateTime selectedDate}) {
    final today = DateTime(now.year, now.month, now.day);
    return (
      firstDate: today,
      lastDate: today.add(const Duration(days: maxScheduleDays)),
      initialDate: selectedDate.isBefore(today) ? today : selectedDate,
    );
  }

  static int incrementParticipants(int current) {
    if (current >= maxParticipants) return current;
    return current + 1;
  }

  static int decrementParticipants(int current) {
    if (current <= minParticipants) return current;
    return current - 1;
  }

  static String? validateTopic(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a study topic or agenda';
    }
    return null;
  }

  static String? validateMeetingPlace(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please specify a campus meeting location';
    }
    return null;
  }

  static String? resolveMeetingPlaceAfterAttach(String currentText) {
    if (currentText.trim().isEmpty) {
      return deviceLocationLabel;
    }
    return null;
  }

  static bool shouldClearMeetingPlaceOnRemove(String currentText) =>
      currentText == deviceLocationLabel;
}
