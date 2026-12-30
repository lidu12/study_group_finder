import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/rest_planner_repository.dart';
import '../../domain/models/study_plan.dart';
import '../../domain/repositories/planner_repository.dart';

final plannerRepositoryProvider = Provider<PlannerRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);

  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  return RestPlannerRepository(
    client,
    Uri.parse(baseUrl).resolve('/study-plans'),
  );
});

class PlannerController extends StateNotifier<AsyncValue<StudyPlan?>> {
  PlannerController(this._repository)
    : super(const AsyncValue.data(null));

  final PlannerRepository _repository;

  String? normalizeTopic(String rawTopic) =>
      StudyPlanRules.normalizeValidTopic(rawTopic);

  Future<void> generatePlan({
    required String topic,
    required double hours,
    required String goal,
  }) async {
    state = const AsyncValue.loading();

    try {
      final plan = await _repository.generateStudyPlan(
        topic: topic,
        hours: hours,
        goal: goal,
      );

      if (mounted) state = AsyncValue.data(plan);
    } catch (error, stackTrace) {
      if (mounted) state = AsyncValue.error(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final plannerControllerProvider =
    StateNotifierProvider<PlannerController, AsyncValue<StudyPlan?>>((ref) {
      final repository = ref.watch(plannerRepositoryProvider);
      return PlannerController(repository);
    });