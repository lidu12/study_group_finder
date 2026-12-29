import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../profile/presentation/profile_provider.dart';
import '../../data/session_location_service.dart';
import '../../domain/study_session.dart';
import '../sessions_provider.dart';

class CreateSessionScreen extends ConsumerStatefulWidget {
  const CreateSessionScreen({super.key});

  @override
  ConsumerState<CreateSessionScreen> createState() =>
      _CreateSessionScreenState();
}

class _CreateSessionScreenState extends ConsumerState<CreateSessionScreen> {
  static const _deviceLocationLabel = 'Device location';

  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  final _locationController = TextEditingController(
    text: 'AAU 4 Kilo Campus Library, Study Hall',
  );

  String _selectedCourse = 'SEng3112';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 14, minute: 0);
  int _maxParticipants = 5;
  SessionCoordinates? _attachedLocation;
  bool _locating = false;
  bool _publishing = false;

  @override
  void dispose() {
    _topicController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _attachDeviceLocation() async {
    if (_locating || _publishing) return;
    setState(() => _locating = true);

    try {
      final location = await ref
          .read(sessionLocationServiceProvider)
          .currentLocation();

      if (!mounted) return;
      setState(() {
        _attachedLocation = location;
        if (_locationController.text.trim().isEmpty) {
          _locationController.text = _deviceLocationLabel;
        }
      });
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
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _removeLocation() {
    setState(() {
      _attachedLocation = null;
      if (_locationController.text == _deviceLocationLabel) {
        _locationController.clear();
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _publishSession() async {
    if (_publishing || _locating || !_formKey.currentState!.validate()) return;
    setState(() => _publishing = true);

    final formattedDate =
        '${_selectedDate.year}-'
        '${_selectedDate.month.toString().padLeft(2, '0')}-'
        '${_selectedDate.day.toString().padLeft(2, '0')}';
    final formattedTime = _selectedTime.format(context);
    final organizerName = ref.read(profileProvider).name;

    try {
      await ref
          .read(sessionsProvider.notifier)
          .add(
            StudySession(
              id: 'sess_${DateTime.now().microsecondsSinceEpoch}',
              courseCode: _selectedCourse,
              topic: _topicController.text.trim(),
              date: formattedDate,
              startTime: formattedTime,
              endTime: TimeOfDay(
                hour: (_selectedTime.hour + 2) % 24,
                minute: _selectedTime.minute,
              ).format(context),
              meetingPlace: _locationController.text.trim(),
              organizerName: organizerName,
              memberNames: [organizerName],
              isJoined: true,
              latitude: _attachedLocation?.latitude,
              longitude: _attachedLocation?.longitude,
              maxParticipants: _maxParticipants,
            ),
          );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the study session.')),
      );
      return;
    } finally {
      if (mounted) setState(() => _publishing = false);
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
    final busy = _locating || _publishing;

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
                initialValue: _selectedCourse,
                isExpanded: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'SEng3112',
                    child: Text('SEng3112 - Mobile Applications'),
                  ),
                  DropdownMenuItem(
                    value: 'SEng3121',
                    child: Text('SEng3121 - Software Architecture'),
                  ),
                  DropdownMenuItem(
                    value: 'CS3101',
                    child: Text('CS3101 - Operating Systems'),
                  ),
                  DropdownMenuItem(
                    value: 'SEng4131',
                    child: Text('SEng4131 - Artificial Intelligence'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _selectedCourse = value);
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
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a study topic or agenda';
                  }
                  return null;
                },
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
                            '${_selectedDate.year}-${_selectedDate.month}-${_selectedDate.day}',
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
                          label: Text(_selectedTime.format(context)),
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
                  onPressed: busy ? null : _attachDeviceLocation,
                  icon: const Icon(Icons.my_location, size: 16),
                  label: Text(
                    _locating ? 'Getting location…' : 'Use my location',
                  ),
                ),
              ),
              if (_attachedLocation != null) ...[
                const Text('Location attached', style: AppTextStyles.caption),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: busy ? null : _removeLocation,
                    child: const Text('Remove location'),
                  ),
                ),
              ],
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  hintText: 'Campus location or room number',
                  prefixIcon: const Icon(Icons.place_outlined),
                  suffixIcon: _attachedLocation != null
                      ? const Icon(
                          Icons.gps_fixed,
                          color: AppColors.primary,
                          size: 20,
                        )
                      : null,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please specify a campus meeting location';
                  }
                  return null;
                },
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
                    onPressed: _maxParticipants > 2
                        ? () => setState(() => _maxParticipants--)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('$_maxParticipants', style: AppTextStyles.h2),
                  ),
                  IconButton.outlined(
                    tooltip: 'Increase maximum attendees',
                    icon: const Icon(Icons.add, size: 18),
                    onPressed: _maxParticipants < 15
                        ? () => setState(() => _maxParticipants++)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: busy ? null : _publishSession,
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
