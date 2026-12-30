import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/mock_data/mock_seeds.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/student_profile.dart';
import 'profile_provider.dart';

enum ProfileCoursesStatus {
  loadingAuth,
  authError,
  signedOut,
  loadingProfile,
  profileError,
  incompleteProfile,
  ready,
}

class ProfileCoursesState {
  const ProfileCoursesState({
    required this.status,
    required this.profile,
    required this.account,
    required this.courses,
    required this.saving,
  });

  final ProfileCoursesStatus status;
  final StudentProfile profile;
  final AuthAccount? account;
  final List<CourseOption> courses;
  final bool saving;

  bool get isSignedIn => account != null;

  bool get isAuthActionDisabled =>
      saving || status == ProfileCoursesStatus.loadingAuth;
}

final profileCoursesCatalogProvider = Provider<List<CourseOption>>((ref) {
  return MockSeeds.courses
      .map(CourseOption.fromSeed)
      .toList(growable: false);
});

final profileCoursesControllerProvider =
    StateNotifierProvider.autoDispose<ProfileCoursesController, bool>(
      ProfileCoursesController.new,
    );

class ProfileCoursesController extends StateNotifier<bool> {
  ProfileCoursesController(this._ref) : super(false);

  final Ref _ref;

  void retryAuth() => _ref.invalidate(authProvider);

  void retrySavedProfile(String uid) =>
      _ref.invalidate(savedProfileProvider(uid));

  Future<void> signOut() async {
    await _ref.read(authControllerProvider).signOut();
    _ref.invalidate(profileProvider);
  }

  Future<void> toggleCourse(String courseId) {
    return _runSaving(
      () => _ref.read(profileProvider.notifier).toggleCourse(courseId),
    );
  }

  Future<void> addAvailability({
    required String dayOfWeek,
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
  }) {
    final slot = ProfileAvailabilityDomain.createSlot(
      dayOfWeek: dayOfWeek,
      startHour: startHour,
      startMinute: startMinute,
      endHour: endHour,
      endMinute: endMinute,
    );
    return _runSaving(
      () => _ref.read(profileProvider.notifier).addAvailability(slot),
    );
  }

  Future<void> removeAvailability(AvailabilitySlot slot) {
    return _runSaving(
      () => _ref.read(profileProvider.notifier).removeAvailability(slot),
    );
  }

  Future<void> completeProfile(String uid, StudentProfile profile) {
    return _runSaving(
      () => _ref.read(profileProvider.notifier).completeProfile(uid, profile),
    );
  }

  Future<void> _runSaving(Future<void> Function() action) async {
    if (state) return;
    state = true;
    try {
      await action();
    } finally {
      if (mounted) state = false;
    }
  }
}

final profileCoursesStateProvider =
    Provider.autoDispose<ProfileCoursesState>((ref) {
  final user = ref.watch(profileProvider);
  final catalog = ref.watch(profileCoursesCatalogProvider);
  final auth = ref.watch(authProvider);
  final account = auth.valueOrNull;
  final saving = ref.watch(profileCoursesControllerProvider);

  final ProfileCoursesStatus status;
  if (auth.isLoading) {
    status = ProfileCoursesStatus.loadingAuth;
  } else if (auth.hasError) {
    status = ProfileCoursesStatus.authError;
  } else if (account == null) {
    status = ProfileCoursesStatus.signedOut;
  } else {
    final saved = ref.watch(savedProfileProvider(account.uid));
    if (saved.isLoading) {
      status = ProfileCoursesStatus.loadingProfile;
    } else if (saved.hasError) {
      status = ProfileCoursesStatus.profileError;
    } else if (saved.valueOrNull == null) {
      status = ProfileCoursesStatus.incompleteProfile;
    } else {
      status = ProfileCoursesStatus.ready;
    }
  }

  return ProfileCoursesState(
    status: status,
    profile: user,
    account: account,
    courses: catalog,
    saving: saving,
  );
});
