import 'package:flutter/material.dart';

import '../../domain/student_profile.dart';

Future<StudentProfile?> showCompleteProfileDialog(
  BuildContext context, {
  required String email,
}) {
  final formKey = GlobalKey<FormState>();

  var name = '';
  var studentId = '';
  var department = '';
  var year = 1;

  TextFormField requiredField(String label, ValueChanged<String> save) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        return (value ?? '').trim().isEmpty ? 'Enter $label' : null;
      },
      onSaved: (value) => save(value!.trim()),
    );
  }

  return showDialog<StudentProfile>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Complete profile'),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              requiredField('Full name', (value) => name = value),
              requiredField('Student ID', (value) => studentId = value),
              requiredField('Department', (value) => department = value),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Year of study'),
                initialValue: '1',
                keyboardType: TextInputType.number,
                validator: (value) {
                  final number = int.tryParse((value ?? '').trim());

                  if (number == null ||
                      !ProfileAvailabilityDomain.isValidStudyYear(number)) {
                    return 'Enter a year from 1 to 5.';
                  }

                  return null;
                },
                onSaved: (value) => year = int.parse(value!.trim()),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final form = formKey.currentState!;

            if (!form.validate()) return;

            form.save();

            Navigator.pop(
              dialogContext,
              StudentProfile(
                name: name,
                email: email,
                studentId: studentId,
                department: department,
                yearOfStudy: year,
                enrolledCourseIds: const {},
                availability: const [],
              ),
            );
          },
          child: const Text('Save profile'),
        ),
      ],
    ),
  );
}

