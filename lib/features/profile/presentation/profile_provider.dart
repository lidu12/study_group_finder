import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_repository.dart';
import '../data/firestore_profile_repository.dart';
import '../data/in_memory_profile_repository.dart';
import '../domain/profile_repository.dart';
import '../domain/remote_profile_repository.dart';
import '../domain/student_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => InMemoryProfileRepository(),
);

final remoteProfileRepositoryProvider = Provider<RemoteProfileRepository>(
  (ref) => FirestoreProfileRepository(FirebaseFirestore.instance),
);

// The app connects this to Firebase Auth in main.dart.
// Signed-out users and tests use the in-memory demo profile.
final profileAccountProvider = Provider<AsyncValue<AuthAccount?>>(
  (ref) => const AsyncData<AuthAccount?>(null),
);

final savedProfileProvider = StreamProvider.autoDispose
    .family<StudentProfile?, String>(
      (ref, uid) =>
          ref.watch(remoteProfileRepositoryProvider).watchProfile(uid),
    );

final profileProvider =
    StateNotifierProvider<ProfileController, StudentProfile>((ref) {
      final local = ref.watch(profileRepositoryProvider);
      final auth = ref.watch(profileAccountProvider);

      if (auth.isLoading || auth.hasError) {
        return ProfileController(local, initialProfile: _pendingProfile(''));
      }

      final account = auth.valueOrNull;
      if (account == null) return ProfileController(local);

      final saved = ref.watch(savedProfileProvider(account.uid));
      final remote = ref.watch(remoteProfileRepositoryProvider);

      return ProfileController(
        local,
        initialProfile: saved.valueOrNull ?? _pendingProfile(account.email),
        updateRemote: (change) => remote.updateProfile(account.uid, change),
        completeRemote: (expectedUid, profile) async {
          if (account.uid == expectedUid) {
            await remote.createIfMissing(expectedUid, profile);
          }
        },
      );
    });

StudentProfile _pendingProfile(String email) {
  return StudentProfile(
    name: 'Student',
    email: email,
    department: '',
    yearOfStudy: 0,
    enrolledCourseIds: const {},
    availability: const [],
  );
}

class ProfileController extends StateNotifier<StudentProfile> {
  ProfileController(
    this._repository, {
    StudentProfile? initialProfile,
    this._updateRemote,
    this._completeRemote,
  }) : super(initialProfile ?? _repository.read());

  final ProfileRepository _repository;
  final Future<void> Function(ProfileChange change)? _updateRemote;
  final Future<void> Function(String expectedUid, StudentProfile profile)?
  _completeRemote;

  Future<void> completeProfile(
    String expectedUid,
    StudentProfile profile,
  ) async {
    if (!mounted) return;
    await _completeRemote?.call(expectedUid, profile);
  }

  Future<void> _change(ProfileChange change) async {
    final updateRemote = _updateRemote;

    if (updateRemote != null) {
      await updateRemote(change);
      return;
    }

    final updated = change(state);
    _repository.save(updated);
    state = updated;
  }

  Future<void> toggleCourse(String id) {
    return _change((profile) {
      final courses = {...profile.enrolledCourseIds};

      if (!courses.remove(id)) {
        courses.add(id);
      }

      return profile.copyWith(enrolledCourseIds: courses);
    });
  }

  Future<void> addAvailability(AvailabilitySlot slot) {
    return _change((profile) {
      return profile.copyWith(availability: [...profile.availability, slot]);
    });
  }

  Future<void> removeAvailability(AvailabilitySlot slot) {
    return _change((profile) {
      final slots = [...profile.availability]..remove(slot);
      return profile.copyWith(availability: slots);
    });
  }
}
