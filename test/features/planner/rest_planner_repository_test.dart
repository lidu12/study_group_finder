import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:study_group_finder/features/planner/data/rest_planner_repository.dart';

void main() {
  final endpoint = Uri.parse('http://localhost:8000/study-plans');

  Future<void> generate(RestPlannerRepository repository) async {
    await repository.generateStudyPlan(
      topic: 'Flutter',
      hours: 1,
      goal: 'Practice',
    );
  }

  test('decodes and saves the backend agenda', () async {
    final client = MockClient((request) async {
      expect(request.url, endpoint);
      expect(request.method, 'POST');
      expect(jsonDecode(request.body)['hours'], 1);
      return http.Response(
        '{"items":[{"order":1,"durationMinutes":60,"title":"Practice",'
        '"description":"Build a screen","isBreak":false}]}',
        200,
      );
    });
    final repository = RestPlannerRepository(client, endpoint);
    await generate(repository);
    final plans = await repository.getSavedPlans();
    expect(plans.single.items.single.durationMinutes, 60);
  });

  test('reports a timed-out request as a timeout', () async {
    final client = MockClient((_) async => throw TimeoutException('test'));
    final repository = RestPlannerRepository(client, endpoint);
    await expectLater(
      generate(repository),
      throwsA(
        isA<PlannerRequestFailure>().having(
          (error) => error.message,
          'message',
          contains('took too long'),
        ),
      ),
    );
  });

  test('reports malformed successful responses as unreadable plans', () async {
    final client = MockClient(
      (_) async => http.Response('{"items":null}', 200),
    );
    final repository = RestPlannerRepository(client, endpoint);
    await expectLater(
      generate(repository),
      throwsA(
        isA<PlannerRequestFailure>().having(
          (error) => error.message,
          'message',
          contains('unreadable'),
        ),
      ),
    );
  });

  test(
    'reports a refused server response and leaves saved plans empty',
    () async {
      final client = MockClient((_) async => http.Response('{}', 503));
      final repository = RestPlannerRepository(client, endpoint);

      await expectLater(
        generate(repository),
        throwsA(
          isA<PlannerRequestFailure>().having(
            (error) => error.message,
            'message',
            contains('server could not generate'),
          ),
        ),
      );
      expect(await repository.getSavedPlans(), isEmpty);
    },
  );

  test('rejects an agenda whose duration disagrees with the request', () async {
    final client = MockClient(
      (_) async => http.Response(
        '{"items":[{"order":1,"durationMinutes":45,"title":"Practice",'
        '"description":"Build a screen","isBreak":false}]}',
        200,
      ),
    );
    final repository = RestPlannerRepository(client, endpoint);

    await expectLater(
      generate(repository),
      throwsA(
        isA<PlannerRequestFailure>().having(
          (error) => error.message,
          'message',
          contains('unreadable'),
        ),
      ),
    );
    expect(await repository.getSavedPlans(), isEmpty);
  });
}
