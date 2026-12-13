import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/remote_profile_repository.dart';
import '../domain/student_profile.dart';

final class FirestoreProfileRepository implements RemoteProfileRepository {
  FirestoreProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _document(String uid) {
    return _firestore.collection('profiles').doc(uid);
  }

  @override
  Stream<StudentProfile?> watchProfile(String uid) {
    return _document(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : _decode(data);
    });
  }

  @override
  Future<void> createIfMissing(String uid, StudentProfile profile) {
    final document = _document(uid);

    return _firestore.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(document);

      if (!snapshot.exists) {
        transaction.set(document, _encode(profile));
      }
    });
  }

  @override
  Future<void> updateProfile(String uid, ProfileChange change) {
    final document = _document(uid);

    return _firestore.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(document);
      final data = snapshot.data();

      if (data == null) {
        throw StateError('Complete your profile before editing it.');
      }

      final updated = change(_decode(data));
      transaction.update(document, _encode(updated));
    });
  }

  Map<String, dynamic> _encode(StudentProfile profile) {
    return {
      'name': profile.name,
      'email': profile.email,
      'studentId': profile.studentId,
      'department': profile.department,
      'yearOfStudy': profile.yearOfStudy,
      'enrolledCourseIds': profile.enrolledCourseIds.toList(),
      'availability': [
        for (final slot in profile.availability)
          {
            'dayOfWeek': slot.dayOfWeek,
            'startTime': slot.startTime,
            'endTime': slot.endTime,
          },
      ],
    };
  }

  StudentProfile _decode(Map<String, dynamic> data) {
    return StudentProfile(
      name: data['name'] as String,
      email: data['email'] as String,
      studentId: data['studentId'] as String?,
      department: data['department'] as String,
      yearOfStudy: data['yearOfStudy'] as int,
      enrolledCourseIds: Set<String>.from(data['enrolledCourseIds'] as List),
      availability: (data['availability'] as List)
          .map(
            (slot) => AvailabilitySlot.fromSeed(
              Map<String, dynamic>.from(slot as Map),
            ),
          )
          .toList(),
    );
  }
}
