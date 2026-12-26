import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/models/study_plan.dart';
import '../domain/repositories/planner_repository.dart';

class PlannerRequestFailure implements Exception {
  const PlannerRequestFailure(this.message);

  final String message;
}

class RestPlannerRepository implements PlannerRepository {
  RestPlannerRepository(this._client, this._endpoint);

  final http.Client _client;
  final Uri _endpoint;
  final List<StudyPlan> _savedPlans = [];

  @override
  Future<StudyPlan> generateStudyPlan({
    required String topic,
    required double hours,
    required String goal,
  }) async {
    try {
      final response = await _client
          .post(
            _endpoint,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'topic': topic, 'hours': hours, 'goal': goal}),
          )
          .timeout(const Duration(seconds: 90));

      if (response.statusCode != 200) {
        throw const PlannerRequestFailure(
          'The server could not generate a plan. Try again.',
        );
      }

      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final items = (data['items'] as List<dynamic>)
          .map((item) => StudyPlanItem.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);

      if (items.isEmpty ||
          items.any((item) => item.durationMinutes <= 0) ||
          items.fold<int>(0, (sum, item) => sum + item.durationMinutes) !=
              (hours * 60).round()) {
        throw const FormatException('The backend returned an invalid plan.');
      }

      final createdAt = DateTime.now();
      final plan = StudyPlan(
        id: 'plan_${createdAt.microsecondsSinceEpoch}',
        topic: topic,
        totalHours: hours,
        goal: goal,
        items: items,
        createdAt: createdAt,
      );
      _savedPlans.add(plan);
      return plan;
    } on TimeoutException {
      throw const PlannerRequestFailure(
        'The plan took too long to generate. Try again.',
      );
    } on http.ClientException {
      throw const PlannerRequestFailure(
        'Could not reach the planner server. Check your connection.',
      );
    } on FormatException {
      throw const PlannerRequestFailure(
        'The server returned an unreadable study plan.',
      );
    } on TypeError {
      throw const PlannerRequestFailure(
        'The server returned an unreadable study plan.',
      );
    }
  }

  @override
  Future<List<StudyPlan>> getSavedPlans() async =>
      List<StudyPlan>.unmodifiable(_savedPlans);
}
