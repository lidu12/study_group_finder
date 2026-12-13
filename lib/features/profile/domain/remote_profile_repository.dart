import 'student_profile.dart';

typedef ProfileChange = StudentProfile Function(StudentProfile profile);

abstract interface class RemoteProfileRepository {
  Stream<StudentProfile?> watchProfile(String uid);

  Future<void> createIfMissing(String uid, StudentProfile profile);

  Future<void> updateProfile(String uid, ProfileChange change);
}
