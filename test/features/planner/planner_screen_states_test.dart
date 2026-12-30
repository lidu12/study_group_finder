import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:study_group_finder/features/planner/data/rest_planner_repository.dart';
import 'package:study_group_finder/features/planner/presentation/controllers/planner_controller.dart';
import 'package:study_group_finder/features/planner/presentation/screens/ai_planner_screen.dart';

void main() {
  final errors = <String, Future<http.Response> Function()>{
    'The plan took too long to generate. Try again.': () async =>
        throw TimeoutException('Test timeout'),
    'The server returned an unreadable study plan.': () async =>
        http.Response('{"items":null}', 200),
  };

  for (final scenario in errors.entries) {
    testWidgets('the planner displays: ${scenario.key}', (tester) async {
      final client = MockClient((_) => scenario.value());
      addTearDown(client.close);
      await tester.binding.setSurfaceSize(const Size(800, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            plannerRepositoryProvider.overrideWithValue(
              RestPlannerRepository(
                client,
                Uri.parse('https://example.test/study-plans'),
              ),
            ),
          ],
          child: const MaterialApp(home: AiPlannerScreen()),
        ),
      );

      await _confirmPlan(tester);
      await tester.pumpAndSettle();

      expect(find.text(scenario.key), findsOneWidget);
      expect(find.text('Generated Agenda'), findsNothing);
      expect(find.text('Generate Study Plan'), findsOneWidget);
    });
  }

  testWidgets(
    'the planner shows progress and lets the student retry after a rejection',
    (tester) async {
      final rejected = Completer<http.Response>();
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        if (requests == 1) return rejected.future;
        return http.Response(
          '{"items":[{"order":1,"durationMinutes":180,"title":"Practice topic",'
          '"description":"Review examples","isBreak":false}]}',
          200,
        );
      });
      addTearDown(client.close);
      await tester.binding.setSurfaceSize(const Size(800, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            plannerRepositoryProvider.overrideWithValue(
              RestPlannerRepository(
                client,
                Uri.parse('https://example.test/study-plans'),
              ),
            ),
          ],
          child: const MaterialApp(home: AiPlannerScreen()),
        ),
      );

      expect(find.text('Generated Agenda'), findsNothing);
      await _confirmPlan(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      rejected.complete(http.Response('{}', 503));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.text('The server could not generate a plan. Try again.'),
        findsOneWidget,
      );
      expect(find.text('Generated Agenda'), findsNothing);

      await _confirmPlan(tester);
      await tester.pumpAndSettle();
      expect(find.text('Practice topic'), findsOneWidget);
      expect(
        find.text('The server could not generate a plan. Try again.'),
        findsNothing,
      );
      expect(requests, 2);
    },
  );
}

Future<void> _confirmPlan(WidgetTester tester) async {
  final button = find.text('Generate Study Plan');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Generate plan'));
}
