import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/auth/presentation/auth_provider.dart';
import 'package:study_group_finder/features/profile/domain/profile_repository.dart';
import 'package:study_group_finder/features/profile/domain/remote_profile_repository.dart';
import 'package:study_group_finder/features/profile/domain/student_profile.dart';
import 'package:study_group_finder/features/profile/presentation/profile_controller.dart';
import 'package:study_group_finder/features/profile/presentation/profile_provider.dart';

const _account = AuthAccount(uid: 'u1', email: 'student@example.test');

const _savedProfile = StudentProfile(
  name: 'Selam',
  email: 'student@example.test',
  department: 'Software Engineering',
  yearOfStudy: 3,
  studentId: 'UGR/0001/16',
  enrolledCourseIds: {'course_01'},
  availability: [],
);

void main() {
  test('ProfileAvailabilityDomain formats times, slots, and years', () {
    expect(ProfileAvailabilityDomain.weekDays, hasLength(7));
    expect(ProfileAvailabilityDomain.formatTime24(9, 5), '09:05');
    expect(ProfileAvailabilityDomain.formatTime24(14, 30), '14:30');

    final slot = ProfileAvailabilityDomain.createSlot(
      dayOfWeek: 'Tuesday',
      startHour: 8,
      startMinute: 0,
      endHour: 10,
      endMinute: 15,
    );
    expect(slot.dayOfWeek, 'Tuesday');
    expect(slot.startTime, '08:00');
    expect(slot.endTime, '10:15');

    expect(ProfileAvailabilityDomain.isValidStudyYear(0), isFalse);
    expect(ProfileAvailabilityDomain.isValidStudyYear(1), isTrue);
    expect(ProfileAvailabilityDomain.isValidStudyYear(5), isTrue);
    expect(ProfileAvailabilityDomain.isValidStudyYear(6), isFalse);
  });

  test('profileCoursesStateProvider reflects auth and saved profile states', () async {
    final authController = StreamController<AuthAccount?>();
    final remoteController = StreamController<StudentProfile?>();
    addTearDown(() async {
      await authController.close();
      await remoteController.close();
    });

    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          _FakeAuthRepository(authController.stream),
        ),
        profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
        profileRepositoryProvider.overrideWithValue(
          _FakeProfileRepository(_savedProfile),
        ),
        remoteProfileRepositoryProvider.overrideWithValue(
          _StreamRemoteProfileRepository(remoteController.stream),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(profileCoursesStateProvider).status,
      ProfileCoursesStatus.loadingAuth,
    );

    authController.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(profileCoursesStateProvider).status,
      ProfileCoursesStatus.signedOut,
    );

    authController.add(_account);
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(profileCoursesStateProvider).status,
      ProfileCoursesStatus.loadingProfile,
    );

    remoteController.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(profileCoursesStateProvider).status,
      ProfileCoursesStatus.incompleteProfile,
    );

    remoteController.add(_savedProfile);
    await Future<void>.delayed(Duration.zero);
    final ready = container.read(profileCoursesStateProvider);
    expect(ready.status, ProfileCoursesStatus.ready);
    expect(ready.isSignedIn, isTrue);
    expect(ready.courses, isNotEmpty);
  });

  test('ProfileCoursesController updates courses, availability, and auth', () async {
    var failAuth = true;
    final authRepo = _DynamicAuthRepository(
      onWatch: () => failAuth
          ? Stream<AuthAccount?>.error(StateError('Auth error'))
          : Stream<AuthAccount?>.value(_account),
    );
    final localRepo = _FakeProfileRepository(_savedProfile);
    final remoteRepo = _FakeRemoteProfileRepository(_savedProfile);
    addTearDown(remoteRepo.dispose);

    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepo),
        profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
        profileRepositoryProvider.overrideWithValue(localRepo),
        remoteProfileRepositoryProvider.overrideWithValue(remoteRepo),
      ],
    );
    addTearDown(container.dispose);
    container.listen(profileCoursesStateProvider, (_, _) {});

    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(profileCoursesStateProvider).status,
      ProfileCoursesStatus.authError,
    );

    failAuth = false;
    final controller = container.read(profileCoursesControllerProvider.notifier);
    controller.retryAuth();
    await container.read(authProvider.future);
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(profileCoursesStateProvider).status,
      ProfileCoursesStatus.ready,
    );

    await controller.toggleCourse('course_02');
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(profileCoursesStateProvider).profile.enrolledCourseIds,
      containsAll({'course_01', 'course_02'}),
    );

    await controller.addAvailability(
      dayOfWeek: 'Friday',
      startHour: 15,
      startMinute: 0,
      endHour: 17,
      endMinute: 30,
    );
    await Future<void>.delayed(Duration.zero);
    final slots = container.read(profileCoursesStateProvider).profile.availability;
    expect(slots, hasLength(1));
    expect(slots.single.startTime, '15:00');

    await controller.removeAvailability(slots.single);
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(profileCoursesStateProvider).profile.availability,
      isEmpty,
    );

    await controller.signOut();
    expect(authRepo.signOutCalls, 1);
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._stream);

  final Stream<AuthAccount?> _stream;

  @override
  Future<void> register({required String email, required String password}) async {}

  @override
  Future<void> signIn({required String email, required String password}) async {}

  @override
  Future<void> signOut() async {}

  @override
  Stream<AuthAccount?> watchAccount() => _stream;
}

class _DynamicAuthRepository implements AuthRepository {
  _DynamicAuthRepository({required this.onWatch});

  final Stream<AuthAccount?> Function() onWatch;
  int signOutCalls = 0;

  @override
  Future<void> register({required String email, required String password}) async {}

  @override
  Future<void> signIn({required String email, required String password}) async {}

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }

  @override
  Stream<AuthAccount?> watchAccount() => onWatch();
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this._profile);

  StudentProfile _profile;

  @override
  StudentProfile read() => _profile;

  @override
  void save(StudentProfile value) {
    _profile = value;
  }
}

class _StreamRemoteProfileRepository implements RemoteProfileRepository {
  _StreamRemoteProfileRepository(this._stream);

  final Stream<StudentProfile?> _stream;

  @override
  Future<void> createIfMissing(String uid, StudentProfile profile) async {}

  @override
  Future<void> updateProfile(String uid, ProfileChange change) async {}

  @override
  Stream<StudentProfile?> watchProfile(String uid) => _stream;
}

class _FakeRemoteProfileRepository implements RemoteProfileRepository {
  _FakeRemoteProfileRepository(this._current);

  StudentProfile? _current;
  final _controller = StreamController<StudentProfile?>.broadcast();

  @override
  Future<void> createIfMissing(String uid, StudentProfile profile) async {
    _current ??= profile;
    _controller.add(_current);
  }

  @override
  Future<void> updateProfile(String uid, ProfileChange change) async {
    if (_current != null) {
      _current = change(_current!);
      _controller.add(_current);
    }
  }

  @override
  Stream<StudentProfile?> watchProfile(String uid) async* {
    yield _current;
    yield* _controller.stream;
  }

  Future<void> dispose() => _controller.close();
}
