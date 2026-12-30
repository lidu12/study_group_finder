import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../domain/student_profile.dart';
import '../profile_controller.dart';
import 'complete_profile_dialog.dart';

class ProfileCoursesScreen extends ConsumerWidget {
  const ProfileCoursesScreen({super.key});

  Future<void> _saveChange(
    BuildContext context,
    Future<void> Function() save,
  ) async {
    try {
      await save();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your profile. Please try again.'),
        ),
      );
    }
  }

  Future<void> _completeProfile(
    BuildContext context,
    ProfileCoursesController controller,
    AuthAccount account,
  ) async {
    final profile = await showCompleteProfileDialog(
      context,
      email: account.email,
    );

    if (!context.mounted || profile == null) return;

    await _saveChange(
      context,
      () => controller.completeProfile(account.uid, profile),
    );
  }

  Future<void> _handleAuthButton(
    BuildContext context,
    ProfileCoursesController controller,
    bool signedIn,
  ) async {
    if (!signedIn) {
      context.go('/login');
      return;
    }

    try {
      await controller.signOut();
      if (!context.mounted) return;
      context.go('/login');
    } on AuthFailure catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  void _showAddSlotDialog(
    BuildContext context,
    WidgetRef ref,
  ) {
    var selectedDay = ProfileAvailabilityDomain.defaultDay;
    var startTime = const TimeOfDay(
      hour: ProfileAvailabilityDomain.defaultStartHour,
      minute: ProfileAvailabilityDomain.defaultStartMinute,
    );
    var endTime = const TimeOfDay(
      hour: ProfileAvailabilityDomain.defaultEndHour,
      minute: ProfileAvailabilityDomain.defaultEndMinute,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final saving = ref.read(profileCoursesControllerProvider);
            final startText = ProfileAvailabilityDomain.formatTime24(
              startTime.hour,
              startTime.minute,
            );
            final endText = ProfileAvailabilityDomain.formatTime24(
              endTime.hour,
              endTime.minute,
            );

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Add Availability Slot',
                        style: AppTextStyles.h2,
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Close availability form',
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedDay,
                    decoration: const InputDecoration(
                      labelText: 'Day of the Week',
                      prefixIcon: Icon(Icons.calendar_month),
                    ),
                    items: ProfileAvailabilityDomain.weekDays
                        .map(
                          (day) => DropdownMenuItem(
                            value: day,
                            child: Text(day),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedDay = val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.access_time),
                          label: Text('Start: $startText'),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: sheetContext,
                              initialTime: startTime,
                            );

                            if (picked != null) {
                              setModalState(() => startTime = picked);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.access_time_filled),
                          label: Text('End: $endText'),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: sheetContext,
                              initialTime: endTime,
                            );

                            if (picked != null) {
                              setModalState(() => endTime = picked);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: saving
                        ? null
                        : () {
                            Navigator.pop(sheetContext);
                            _saveChange(
                              context,
                              () => ref
                                  .read(
                                    profileCoursesControllerProvider.notifier,
                                  )
                                  .addAvailability(
                                    dayOfWeek: selectedDay,
                                    startHour: startTime.hour,
                                    startMinute: startTime.minute,
                                    endHour: endTime.hour,
                                    endMinute: endTime.minute,
                                  ),
                            );
                          },
                    child: const Text('Add Time Slot'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget? _buildProfileStatus(
    BuildContext context,
    ProfileCoursesState state,
    ProfileCoursesController controller,
  ) {
    final account = state.account;

    return switch (state.status) {
      ProfileCoursesStatus.loadingAuth ||
      ProfileCoursesStatus.loadingProfile =>
        const Center(child: CircularProgressIndicator()),
      ProfileCoursesStatus.authError => Center(
        child: TextButton(
          onPressed: controller.retryAuth,
          child: const Text('Could not check sign-in. Retry'),
        ),
      ),
      ProfileCoursesStatus.signedOut => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Sign in to view your profile.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _handleAuthButton(context, controller, false),
              child: const Text('Sign In'),
            ),
          ],
        ),
      ),
      ProfileCoursesStatus.profileError => Center(
        child: TextButton(
          onPressed: account == null
              ? null
              : () => controller.retrySavedProfile(account.uid),
          child: const Text('Could not load your profile. Retry'),
        ),
      ),
      ProfileCoursesStatus.incompleteProfile => Center(
        child: ElevatedButton(
          onPressed: state.saving || account == null
              ? null
              : () => _completeProfile(context, controller, account),
          child: Text(state.saving ? 'Saving…' : 'Complete profile'),
        ),
      ),
      ProfileCoursesStatus.ready => null,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileCoursesStateProvider);
    final controller = ref.read(profileCoursesControllerProvider.notifier);
    final user = state.profile;
    final enrolledCourseIds = user.enrolledCourseIds;
    final availability = user.availability;
    final profileStatus = _buildProfileStatus(context, state, controller);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Courses'),
        actions: [
          IconButton(
            tooltip: state.isSignedIn ? 'Logout' : 'Sign in',
            icon: const Icon(Icons.logout),
            onPressed: state.isAuthActionDisabled
                ? null
                : () => _handleAuthButton(
                    context,
                    controller,
                    state.isSignedIn,
                  ),
          ),
        ],
      ),
      body:
          profileStatus ??
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Student Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.primary,
                        child: Icon(
                          Icons.school,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: AppTextStyles.h2),
                            const SizedBox(height: 4),
                            Text(
                              'ID: ${user.studentId}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              style: AppTextStyles.bodySecondary,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${user.department} • Year ${user.yearOfStudy}',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Enrolled Courses Selection
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Enrolled Courses', style: AppTextStyles.h2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${enrolledCourseIds.length} Selected',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Select the courses you are taking this semester to find '
                  'compatible study groups.',
                  style: AppTextStyles.bodySecondary,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: state.courses.map((course) {
                    final isEnrolled = enrolledCourseIds.contains(course.id);

                    return FilterChip(
                      label: Text(course.label),
                      selected: isEnrolled,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                      onSelected: state.saving
                          ? null
                          : (_) => _saveChange(
                              context,
                              () => controller.toggleCourse(course.id),
                            ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),

                // Weekly Availability Slots
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Weekly Availability', style: AppTextStyles.h2),
                    TextButton.icon(
                      onPressed: state.saving
                          ? null
                          : () => _showAddSlotDialog(context, ref),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Slot'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (availability.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text(
                        'No availability slots added yet.\n'
                        'Click "Add Slot" above to set your study times.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySecondary,
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: availability.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final slot = availability[index];

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${slot.dayOfWeek}: '
                                '${slot.startTime} - ${slot.endTime}',
                                style: AppTextStyles.body,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              onPressed: state.saving
                                  ? null
                                  : () => _saveChange(
                                      context,
                                      () => controller.removeAvailability(slot),
                                    ),
                              tooltip: 'Remove slot',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
    );
  }
}
