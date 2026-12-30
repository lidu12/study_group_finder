// State integration drafted with OpenAI Codex. Team review pending.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../domain/study_group.dart';
import '../course_filter_provider.dart';
import '../find_groups_controller.dart';

class FindGroupsScreen extends ConsumerWidget {
  const FindGroupsScreen({super.key});

  Future<void> _toggleJoin(
    BuildContext context,
    FindGroupsController controller,
    StudyGroup group,
  ) async {
    final bool? joined;
    try {
      joined = await controller.toggleMembership(group);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save group membership.')),
      );
      return;
    }
    if (!context.mounted || joined == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          joined
              ? 'Successfully joined ${group.name}!'
              : 'You left ${group.name}.',
        ),
        backgroundColor: joined ? AppColors.success : AppColors.textSecondary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showCreateGroupDialog(
    BuildContext context,
    FindGroupsController controller,
  ) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String courseCode = creatableGroupCourses.first;
    var saving = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Create Study Group', style: AppTextStyles.h2),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Group Name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a group name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: courseCode,
                    decoration: const InputDecoration(labelText: 'Course'),
                    items: creatableGroupCourses
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) courseCode = val;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Group Description',
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (saving || !formKey.currentState!.validate()) return;
                saving = true;
                try {
                  await controller.createGroup(
                    name: nameCtrl.text,
                    courseCode: courseCode,
                    description: descCtrl.text,
                  );
                } catch (_) {
                  saving = false;
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Could not save the group.')),
                  );
                  return;
                }
                if (!context.mounted || !ctx.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Study group created successfully!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(findGroupsStateProvider);
    final controller = ref.read(findGroupsControllerProvider);
    final groupsState = state.groups;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Study Groups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add_outlined),
            tooltip: 'Create Group',
            onPressed: () => _showCreateGroupDialog(context, controller),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Input
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search groups by course or topic...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: state.hasSearchQuery
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear search',
                        onPressed: controller.clearSearch,
                      )
                    : null,
              ),
            ),
          ),

          // Course Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: groupCourseFilters.map((courseCode) {
                final isSelected = state.selectedCourse == courseCode;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(courseCode),
                    selected: isSelected,
                    onSelected: state.isFilterLoading
                        ? null
                        : (_) => controller.selectCourse(courseCode),
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    checkmarkColor: AppColors.primary,
                  ),
                );
              }).toList(),
            ),
          ),

          if (state.isFilterLoading) const LinearProgressIndicator(),

          if (state.hasFilterError)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Could not load or save the course filter.'),
                  ),
                  TextButton(
                    onPressed: controller.reloadFilter,
                    child: const Text('Reload filter'),
                  ),
                ],
              ),
            ),

          // Results List
          Expanded(
            child: state.isFilterUnavailable
                ? const SizedBox.shrink()
                : groupsState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : groupsState.hasError
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load study groups.'),
                        TextButton(
                          onPressed: () =>
                              controller.retryDiscovery(state.selectedCourse),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _GroupsList(
                    groups: groupsState.valueOrNull ?? const [],
                    onToggleJoin: (group) =>
                        _toggleJoin(context, controller, group),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'create-study-group',
        tooltip: 'Create group',
        onPressed: () => _showCreateGroupDialog(context, controller),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _GroupsList extends StatelessWidget {
  const _GroupsList({required this.groups, required this.onToggleJoin});

  final List<StudyGroup> groups;
  final void Function(StudyGroup group) onToggleJoin;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const Center(
        child: Text(
          'No study groups found matching your search.',
          style: AppTextStyles.bodySecondary,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final group = groups[index];
        final isMember = group.isMember;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      group.courseCode,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.people_outline,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${group.memberCount} members',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(group.name, style: AppTextStyles.h3),
              const SizedBox(height: 6),
              Text(
                group.description,
                style: AppTextStyles.bodySecondary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Created by ${group.creatorName}',
                      style: AppTextStyles.caption,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => onToggleJoin(group),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isMember
                          ? AppColors.surfaceVariant
                          : AppColors.primary,
                      foregroundColor: isMember
                          ? AppColors.textPrimary
                          : Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    child: Text(isMember ? 'Leave Group' : 'Join Group'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
