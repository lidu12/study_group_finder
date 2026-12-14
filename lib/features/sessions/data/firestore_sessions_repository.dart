import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../domain/remote_sessions_repository.dart';
import '../domain/study_session.dart';

class FirestoreSessionsRepository implements RemoteSessionsRepository {
  FirestoreSessionsRepository(FirebaseFirestore firestore)
    : _sessions = firestore.collection('sessions'),
      _firestore = firestore;

  final CollectionReference<Map<String, dynamic>> _sessions;
  final FirebaseFirestore _firestore;

  @override
  Stream<List<StudySession>> watchSessions({required String viewerUid}) {
    return _sessions
        .orderBy('startsAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    _toSession(document.id, document.data(), viewerUid),
              )
              .toList(),
        );
  }

  @override
  Stream<StudySession?> watchSession({
    required String sessionId,
    required String viewerUid,
  }) {
    return _sessions.doc(sessionId).snapshots().map((document) {
      final data = document.data();

      if (data == null) return null;

      return _toSession(document.id, data, viewerUid);
    });
  }

  @override
  Future<String> createSession({
    required StudySession draft,
    required DateTime startsAt,
    required DateTime endsAt,
    required String organizerUid,
  }) async {
    if (!endsAt.isAfter(startsAt)) {
      throw const SessionWriteException('End time must be after start time.');
    }

    final document = await _sessions.add({
      'courseCode': draft.courseCode,
      'topic': draft.topic,
      'startsAt': Timestamp.fromDate(startsAt),
      'endsAt': Timestamp.fromDate(endsAt),
      'meetingPlace': draft.meetingPlace,
      'organizerUid': organizerUid,
      'organizerName': draft.organizerName,
      'members': {organizerUid: draft.organizerName},
      'latitude': draft.latitude,
      'longitude': draft.longitude,
      'maxParticipants': draft.maxParticipants,
    });

    return document.id;
  }

  @override
  Future<void> joinSession({
    required String sessionId,
    required String attendeeUid,
    required String attendeeName,
  }) {
    final document = _sessions.doc(sessionId);

    return _firestore.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(document);
      final data = snapshot.data();

      if (data == null) {
        throw const SessionWriteException('Session not found.');
      }

      final members = Map<String, String>.from(data['members'] as Map);

      if (members.containsKey(attendeeUid)) return;

      final limit = data['maxParticipants'] as int?;

      if (limit != null && members.length >= limit) {
        throw const SessionWriteException('This session is full.');
      }

      members[attendeeUid] = attendeeName;

      transaction.update(document, {'members': members});
    });
  }

  @override
  Future<void> leaveSession({
    required String sessionId,
    required String attendeeUid,
  }) async {
    final document = _sessions.doc(sessionId);
    final snapshot = await document.get();

    if (!snapshot.exists) {
      throw const SessionWriteException('Session not found.');
    }

    final members = Map<String, dynamic>.from(
      snapshot.data()!['members'] as Map,
    );

    if (!members.containsKey(attendeeUid)) return;

    await document.update({'members.$attendeeUid': FieldValue.delete()});
  }

  StudySession _toSession(
    String id,
    Map<String, dynamic> data,
    String viewerUid,
  ) {
    final members = Map<String, String>.from(data['members'] as Map);
    final viewerName = members.remove(viewerUid);

    final startsAt = (data['startsAt'] as Timestamp).toDate().toLocal();
    final endsAt = (data['endsAt'] as Timestamp).toDate().toLocal();

    return StudySession(
      id: id,
      courseCode: data['courseCode'] as String,
      topic: data['topic'] as String,
      date: DateFormat('yyyy-MM-dd').format(startsAt),
      startTime: DateFormat('HH:mm').format(startsAt),
      endTime: DateFormat('HH:mm').format(endsAt),
      meetingPlace: data['meetingPlace'] as String,
      organizerName: data['organizerName'] as String,
      memberNames: [?viewerName, ...members.values],
      isJoined: viewerName != null,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      maxParticipants: data['maxParticipants'] as int?,
    );
  }
}
