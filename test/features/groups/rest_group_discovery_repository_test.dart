import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:study_group_finder/features/groups/data/rest_group_discovery_repository.dart';
import 'package:study_group_finder/features/groups/domain/group_discovery_repository.dart';

void main() {
  final endpoint = Uri.parse('http://127.0.0.1:8000/groups');

  const groupResponse = '''
[
  {
    "id": "grp_001",
    "name": "Flutter & Dart Pioneers",
    "courseCode": "SEng3112",
    "courseName": "Mobile Application Development",
    "description": "Work together on Flutter labs.",
    "creatorName": "Demo Organizer",
    "memberCount": 4
  }
]
''';

  RestGroupDiscoveryRepository createRepository(
    Future<http.Response> Function(http.Request) respond,
  ) {
    final client = MockClient(respond);
    addTearDown(client.close);

    return RestGroupDiscoveryRepository(
      client: client,
      groupsEndpoint: endpoint,
    );
  }

  test('sends the selected course and returns the matching group', () async {
    final repository = createRepository((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/groups');
      expect(request.url.queryParameters, {'course_code': 'SEng3112'});
      return http.Response(groupResponse, 200);
    });

    final groups = await repository.findGroups(courseCode: 'SEng3112');

    expect(groups.single.id, 'grp_001');
    expect(groups.single.courseCode, 'SEng3112');
  });

  test('All sends no filter and an empty response is valid', () async {
    final repository = createRepository((request) async {
      expect(request.url, endpoint);
      return http.Response('[]', 200);
    });

    expect(await repository.findGroups(courseCode: 'All'), isEmpty);
  });

  test('turns a server error into a message the app can show', () async {
    final repository = createRepository(
      (_) async => http.Response('Service unavailable', 503),
    );

    await expectLater(
      repository.findGroups(),
      throwsA(
        isA<GroupDiscoveryException>().having(
          (error) => error.message,
          'message',
          'The server could not load study groups. Please try again.',
        ),
      ),
    );
  });

  test('turns a connection failure into a retryable error message', () async {
    final repository = createRepository(
      (_) async => throw http.ClientException('Connection refused'),
    );

    await expectLater(
      repository.findGroups(),
      throwsA(
        isA<GroupDiscoveryException>().having(
          (error) => error.message,
          'message',
          'Could not connect to the study groups server. Please try again.',
        ),
      ),
    );
  });

  test('rejects an unexpected response shape', () async {
    final repository = createRepository(
      (_) async => http.Response('{"unexpected": true}', 200),
    );

    await expectLater(
      repository.findGroups(),
      throwsA(
        isA<GroupDiscoveryException>().having(
          (error) => error.message,
          'message',
          'The study groups server returned an unexpected response.',
        ),
      ),
    );
  });
}
