import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/domain/remote_profile_repository.dart';
import '../../profile/domain/student_profile.dart';
import '../../profile/presentation/profile_provider.dart';
import '../domain/auth_repository.dart';
import 'auth_provider.dart';

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(
    ref.watch(authRepositoryProvider),
    () => ref.read(remoteProfileRepositoryProvider),
  );
});

enum RegistrationResult { profileSaved, profileNeedsCompletion }

class AuthController {
  AuthController(this._accounts, this._readProfiles);

  final AuthRepository _accounts;
  final RemoteProfileRepository Function() _readProfiles;

  Future<void> signIn({required String email, required String password}) =>
      _accounts.signIn(email: email, password: password);

  Future<void> signOut() => _accounts.signOut();

  Future<RegistrationResult> register({
    required String email,
    required String password,
    required String name,
    required String studentId,
    required String department,
    required int yearOfStudy,
  }) async {
    await _accounts.register(email: email, password: password);
    final account = await _accounts.watchAccount().first;
    if (account == null) {
      throw const AuthFailure(
        'Account created. Please sign in to complete your profile.',
      );
    }

    try {
      await _readProfiles().createIfMissing(
        account.uid,
        StudentProfile(
          name: name,
          email: account.email,
          studentId: studentId,
          department: department,
          yearOfStudy: yearOfStudy,
          enrolledCourseIds: const {},
          availability: const [],
        ),
      );
      return RegistrationResult.profileSaved;
    } catch (_) {
      return RegistrationResult.profileNeedsCompletion;
    }
  }
}
