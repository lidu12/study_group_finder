import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/session_location_service.dart';
import '../../domain/study_session.dart';
import '../create_session_controller.dart';

class CreateSessionScreen extends ConsumerStatefulWidget {
  const CreateSessionScreen({super.key});

  @override
  ConsumerState<CreateSessionScreen> createState() =>
      _CreateSessionScreenState();
}

class _CreateSessionScreenState extends ConsumerState<CreateSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  final _locationController = TextEditingController(
    text: SessionFormDefaults.defaultMeetingPlace,
  );

  @override
  void dispose() {
    _topicController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _attachDeviceLocation() async {
    final controller = ref.read(createSessionControllerProvider.notifier);

    try {
      final updatedPlace = await controller.attachDeviceLocation(
        currentMeetingPlace: _locationController.text,
      );
      if (!mounted) return;
      if (updatedPlace != null) {
        _locationController.text = updatedPlace;
      }
    } on SessionLocationFailure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not get your location. Enter the meeting place manually.',
          ),
        ),
      );
    }
  }

  void _removeLocation() {
    final shouldClear = ref
        .read(createSessionControllerProvider.notifier)
        .removeLocation(currentMeetingPlace: _locationController.text);
    if (shouldClear) {
      _locationController.clear();
    }
  }

  Future<void> _pickDate() async {
    final controller = ref.read(createSessionControllerProvider.notifier);
    final bounds = controller.datePickerBounds();
    final picked = await showDatePicker(
      context: context,
      initialDate: bounds.initialDate,
      firstDate: bounds.firstDate,
      lastDate: bounds.lastDate,
    );
    if (picked != null && mounted) {
      controller.setDate(picked);
    }
  }

  Future<void> _pickTime() async {
    final state = ref.read(createSessionControllerProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.selectedHour,
        minute: state.selectedMinute,
      ),
    );
    if (picked != null && mounted) {
      ref
          .read(createSessionControllerProvider.notifier)
          .setTime(hour: picked.hour, minute: picked.minute);
    }
  }

  Future<void> _publishSession() async {
    final state = ref.read(createSessionControllerProvider);
    if (state.busy || !_formKey.currentState!.validate()) return;

    try {
      await ref
          .read(createSessionControllerProvider.notifier)
          .publish(
            topic: _topicController.text,
            meetingPlace: _locationController.text,
            formatTime: (time) => TimeOfDay.fromDateTime(time).format(context),
          );
    } on PastSessionStartException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
      return;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the study session.')),
      );
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Study session successfully published!'),
        backgroundColor: AppColors.success,
      ),
    );
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createSessionControllerProvider);
    final controller = ref.read(createSessionControllerProvider.notifier);
    final selectedTime = TimeOfDay(
      hour: state.selectedHour,
      minute: state.selectedMinute,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Create Study Session')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Target Course', style: AppTextStyles.h3),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: state.selectedCourse,
                isExpanded: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                items: SessionFormDefaults.courseOptions
                    .map(
                      (option) => DropdownMenuItem(
                        value: option.courseCode,
                        child: Text(option.label),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  if (value != null) controller.setCourse(value);
                },
              ),
              const SizedBox(height: 20),
              const Text('Study Topic & Agenda', style: AppTextStyles.h3),
              const SizedBox(height: 8),
              TextFormField(
                controller: _topicController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Chapter 4 Pipeline & Memory Management',
                  prefixIcon: Icon(Icons.menu_book),
                ),
                validator: SessionFormDefaults.validateTopic,
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Date', style: AppTextStyles.h3),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today, size: 18),
                          label: Text(
                            '${state.selectedDate.year}-'
                            '${state.selectedDate.month}-'
                            '${state.selectedDate.day}',
                          ),
                          onPressed: _pickDate,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Time', style: AppTextStyles.h3),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.access_time, size: 18),
                          label: Text(selectedTime.format(context)),
                          onPressed: _pickTime,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Meeting Place', style: AppTextStyles.h3),
              const SizedBox(height: 8),
              const Text(
                'Enter a meeting place or attach your current coordinates.',
                style: AppTextStyles.caption,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: state.busy ? null : _attachDeviceLocation,
                  icon: const Icon(Icons.my_location, size: 16),
                  label: Text(
                    state.locating ? 'Getting location…' : 'Use my location',
                  ),
                ),
              ),
              if (state.attachedLocation != null) ...[
                const Text('Location attached', style: AppTextStyles.caption),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: state.busy ? null : _removeLocation,
                    child: const Text('Remove location'),
                  ),
                ),
              ],
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  hintText: 'Campus location or room number',
                  prefixIcon: const Icon(Icons.place_outlined),
                  suffixIcon: state.attachedLocation != null
                      ? const Icon(
                          Icons.gps_fixed,
                          color: AppColors.primary,
                          size: 20,
                        )
                      : null,
                ),
                validator: SessionFormDefaults.validateMeetingPlace,
              ),
              const SizedBox(height: 20),
              const Text('Max Attendees', style: AppTextStyles.h3),
              const Text(
                'Recommended size for focus: 3 - 6',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton.outlined(
                    tooltip: 'Decrease maximum attendees',
                    icon: const Icon(Icons.remove, size: 18),
                    onPressed: state.canDecrementParticipants
                        ? controller.decrementParticipants
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '${state.maxParticipants}',
                      style: AppTextStyles.h2,
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'Increase maximum attendees',
                    icon: const Icon(Icons.add, size: 18),
                    onPressed: state.canIncrementParticipants
                        ? controller.incrementParticipants
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: state.busy ? null : _publishSession,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Publish Study Session'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
