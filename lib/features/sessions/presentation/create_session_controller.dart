import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/session_location_service.dart';
import '../domain/study_session.dart';
import 'sessions_provider.dart';

class CreateSessionState {
  const CreateSessionState({
    required this.selectedCourse,
    required this.selectedDate,
    required this.selectedHour,
    required this.selectedMinute,
    required this.maxParticipants,
    this.attachedLocation,
    this.locating = false,
    this.publishing = false,
  });

  final String selectedCourse;
  final DateTime selectedDate;
  final int selectedHour;
  final int selectedMinute;
  final int maxParticipants;
  final SessionCoordinates? attachedLocation;
  final bool locating;
  final bool publishing;

  bool get busy => locating || publishing;

  bool get canDecrementParticipants =>
      maxParticipants > SessionFormDefaults.minParticipants;

  bool get canIncrementParticipants =>
      maxParticipants < SessionFormDefaults.maxParticipants;

  DateTime get scheduledStart => DateTime(
    selectedDate.year,
    selectedDate.month,
    selectedDate.day,
    selectedHour,
    selectedMinute,
  );

  CreateSessionState copyWith({
    String? selectedCourse,
    DateTime? selectedDate,
    int? selectedHour,
    int? selectedMinute,
    int? maxParticipants,
    SessionCoordinates? attachedLocation,
    bool clearAttachedLocation = false,
    bool? locating,
    bool? publishing,
  }) {
    return CreateSessionState(
      selectedCourse: selectedCourse ?? this.selectedCourse,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedHour: selectedHour ?? this.selectedHour,
      selectedMinute: selectedMinute ?? this.selectedMinute,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      attachedLocation: clearAttachedLocation
          ? null
          : (attachedLocation ?? this.attachedLocation),
      locating: locating ?? this.locating,
      publishing: publishing ?? this.publishing,
    );
  }
}

final createSessionControllerProvider =
    StateNotifierProvider.autoDispose<
      CreateSessionController,
      CreateSessionState
    >(CreateSessionController.new);

class CreateSessionController extends StateNotifier<CreateSessionState> {
  CreateSessionController(this._ref)
    : super(
        CreateSessionState(
          selectedCourse: SessionFormDefaults.defaultCourseCode,
          selectedDate: SessionFormDefaults.initialDate(
            _ref.read(sessionClockProvider)(),
          ),
          selectedHour: SessionFormDefaults.defaultStartHour,
          selectedMinute: SessionFormDefaults.defaultStartMinute,
          maxParticipants: SessionFormDefaults.defaultParticipants,
        ),
      );

  final Ref _ref;

  void setCourse(String courseCode) {
    state = state.copyWith(selectedCourse: courseCode);
  }

  void setDate(DateTime date) {
    state = state.copyWith(
      selectedDate: DateTime(date.year, date.month, date.day),
    );
  }

  void setTime({required int hour, required int minute}) {
    state = state.copyWith(selectedHour: hour, selectedMinute: minute);
  }

  void incrementParticipants() {
    state = state.copyWith(
      maxParticipants: SessionFormDefaults.incrementParticipants(
        state.maxParticipants,
      ),
    );
  }

  void decrementParticipants() {
    state = state.copyWith(
      maxParticipants: SessionFormDefaults.decrementParticipants(
        state.maxParticipants,
      ),
    );
  }

  ({DateTime firstDate, DateTime lastDate, DateTime initialDate})
  datePickerBounds() {
    return SessionFormDefaults.datePickerBounds(
      now: _ref.read(sessionClockProvider)(),
      selectedDate: state.selectedDate,
    );
  }

  Future<String?> attachDeviceLocation({
    required String currentMeetingPlace,
  }) async {
    if (state.busy) return null;
    state = state.copyWith(locating: true);
    try {
      final location = await _ref
          .read(sessionLocationServiceProvider)
          .currentLocation();
      if (!mounted) return null;
      state = state.copyWith(attachedLocation: location);
      return SessionFormDefaults.resolveMeetingPlaceAfterAttach(
        currentMeetingPlace,
      );
    } finally {
      if (mounted) {
        state = state.copyWith(locating: false);
      }
    }
  }

  bool removeLocation({required String currentMeetingPlace}) {
    state = state.copyWith(clearAttachedLocation: true);
    return SessionFormDefaults.shouldClearMeetingPlaceOnRemove(
      currentMeetingPlace,
    );
  }

  Future<void> publish({
    required String topic,
    required String meetingPlace,
    required String Function(DateTime) formatTime,
  }) async {
    if (state.busy) return;
    state = state.copyWith(publishing: true);
    try {
      await _ref.read(sessionsProvider.notifier).publish(
        courseCode: state.selectedCourse,
        topic: topic,
        start: state.scheduledStart,
        meetingPlace: meetingPlace,
        formatTime: formatTime,
        latitude: state.attachedLocation?.latitude,
        longitude: state.attachedLocation?.longitude,
        maxParticipants: state.maxParticipants,
      );
    } finally {
      if (mounted) {
        state = state.copyWith(publishing: false);
      }
    }
  }
}
