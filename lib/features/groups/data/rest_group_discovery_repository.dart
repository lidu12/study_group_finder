import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/group_discovery_repository.dart';
import '../domain/study_group.dart';
import 'study_group_dto.dart';

final class RestGroupDiscoveryRepository implements GroupDiscoveryRepository {
  RestGroupDiscoveryRepository({
    required this._client,
    required this._groupsEndpoint,
  });
  final http.Client _client;
  final Uri _groupsEndpoint;

  @override
  Future<List<StudyGroup>> findGroups({String? courseCode}) async {
    final code = courseCode?.trim();
    final uri = code == null || code.isEmpty || code == 'All'
        ? _groupsEndpoint
        : _groupsEndpoint.replace(queryParameters: {'course_code': code});

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        throw const GroupDiscoveryException(
          'The server could not load study groups. Please try again.',
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List<Object?>) {
        throw const FormatException('Expected a list of study groups.');
      }

      return decoded
          .map((item) => StudyGroupDto.fromJson(item).toDomain())
          .toList(growable: false);
    } on TimeoutException {
      throw const GroupDiscoveryException(
        'The request timed out. Please try again.',
      );
    } on http.ClientException {
      throw const GroupDiscoveryException(
        'Could not connect to the study groups server. Please try again.',
      );
    } on FormatException {
      throw const GroupDiscoveryException(
        'The study groups server returned an unexpected response.',
      );
    }
  }
}
