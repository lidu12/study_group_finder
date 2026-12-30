import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/rest_planner_repository.dart';
import '../../domain/models/study_plan.dart';
import '../controllers/planner_controller.dart';

class AiPlannerScreen extends ConsumerStatefulWidget {
  const AiPlannerScreen({super.key});

  @override
  ConsumerState<AiPlannerScreen> createState() => _AiPlannerScreenState();
}

class _AiPlannerScreenState extends ConsumerState<AiPlannerScreen> {
  final _topicController = TextEditingController(
    text: 'Mobile App Architecture & State',
  );

  double _hours = StudyPlanRules.defaultHours;
  String _selectedGoal = StudyPlanRules.defaultGoal;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final topic = ref
        .read(plannerControllerProvider.notifier)
        .normalizeTopic(_topicController.text);

    if (topic == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a study topic between 1 and 120 characters.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final hours = _hours;
    final goal = _selectedGoal;

    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Generate an AI study plan?'),
        content: const SingleChildScrollView(
          child: Text(
            'Your topic, study goal, and available study time will be sent '
            'to our server and Google Gemini to generate your plan.\n\n'
            'Please leave out personal information. AI can make mistakes, '
            'so check the plan before using it.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Generate plan'),
          ),
        ],
      ),
    );

    if (!mounted || agreed != true) return;

    await ref
        .read(plannerControllerProvider.notifier)
        .generatePlan(topic: topic, hours: hours, goal: goal);
  }

  @override
  Widget build(BuildContext context) {
    final planState = ref.watch(plannerControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.primary, size: 22),
            SizedBox(width: 8),
            Flexible(child: Text('AI Study Planner')),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Clear generated plan',
            onPressed: planState.isLoading
                ? null
                : () => ref.read(plannerControllerProvider.notifier).reset(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.psychology_outlined,
                    color: AppColors.primary,
                    size: 28,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Create an AI-generated agenda with study blocks '
                      'and breaks.',
                      style: AppTextStyles.bodySecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Study Topic', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            TextField(
              controller: _topicController,
              decoration: const InputDecoration(
                labelText: 'Study topic',
                hintText: 'e.g., Software Testing & Riverpod Patterns',
                prefixIcon: Icon(Icons.lightbulb_outline),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(
                  child: Text('Available Study Time', style: AppTextStyles.h3),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_hours.toStringAsFixed(1)} Hours',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _hours,
              min: 1,
              max: 6,
              divisions: 10,
              label: '${_hours.toStringAsFixed(1)} hrs',
              activeColor: AppColors.primary,
              onChanged: (value) => setState(() => _hours = value),
            ),
            const SizedBox(height: 16),
            const Text('Learning Goal', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final goal in StudyPlanRules.goals)
                  ChoiceChip(
                    label: Text(goal),
                    selected: _selectedGoal == goal,
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    onSelected: (_) => setState(() => _selectedGoal = goal),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: planState.isLoading ? null : _generate,
              icon: const Icon(Icons.auto_awesome),
              label: Text(
                planState.isLoading
                    ? 'Generating Agenda...'
                    : 'Generate Study Plan',
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 28),
            planState.when(
              data: (plan) {
                if (plan == null) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Generated Agenda',
                            style: AppTextStyles.h2,
                          ),
                        ),
                        Text(
                          '${plan.items.length} Blocks',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: plan.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = plan.items[index];
                        final accent = item.isBreak
                            ? AppColors.secondary
                            : AppColors.primary;

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: item.isBreak
                                ? AppColors.surfaceVariant
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: item.isBreak
                                  ? accent.withValues(alpha: 0.4)
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: accent,
                                child: Text(
                                  '${item.order}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.title,
                                            style: AppTextStyles.h3.copyWith(
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${item.durationMinutes} min',
                                          style: AppTextStyles.caption.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.description,
                                      style: AppTextStyles.bodySecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  error is PlannerRequestFailure
                      ? error.message
                      : 'Could not generate a study plan. Please try again.',
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
