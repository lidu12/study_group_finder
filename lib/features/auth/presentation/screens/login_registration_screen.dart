import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../profile/presentation/profile_provider.dart';
import '../auth_provider.dart';
import '../../domain/auth_repository.dart';
import '../../../profile/domain/student_profile.dart';

class LoginRegistrationScreen extends ConsumerStatefulWidget {
  const LoginRegistrationScreen({super.key});

  @override
  ConsumerState<LoginRegistrationScreen> createState() =>
      _LoginRegistrationScreenState();
}

class _LoginRegistrationScreenState
    extends ConsumerState<LoginRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _submitting = false;

  String? _authError;

  final _nameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedDepartment = 'Software Engineering';
  int _selectedYear = 3;

  final List<String> _departments = [
    'Software Engineering',
    'Computer Science',
    'Electrical & Computer Engineering',
    'Biomedical Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
  ];

  final List<int> _years = [1, 2, 3, 4, 5];

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) {
      return;
    }

    final signingIn = _isLogin;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();
    final studentId = _studentIdController.text.trim();
    final department = _selectedDepartment;
    final year = _selectedYear;

    final repository = ref.read(authRepositoryProvider);

    setState(() {
      _submitting = true;
      _authError = null;
    });

    try {
      if (signingIn) {
        await repository.signIn(email: email, password: password);
      } else {
        await repository.register(email: email, password: password);
      }

      if (!mounted) return;

      if (!signingIn) {
        final account = await repository.watchAccount().first;

        if (!mounted) return;

        if (account == null) {
          throw const AuthFailure(
            'Account created. Please sign in to complete your profile.',
          );
        }

        try {
          await ref
              .read(remoteProfileRepositoryProvider)
              .createIfMissing(
                account.uid,
                StudentProfile(
                  name: name,
                  email: account.email,
                  studentId: studentId,
                  department: department,
                  yearOfStudy: year,
                  enrolledCourseIds: const {},
                  availability: const [],
                ),
              );
        } catch (_) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Your account was created. Open Profile to finish saving your details.',
              ),
            ),
          );

          context.go('/profile');
          return;
        }

        if (!mounted) return;
      }

      context.go('/home');
    } on AuthFailure catch (error) {
      if (!mounted) return;

      setState(() {
        _authError = error.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App Logo & Header
                  const Icon(
                    Icons.school_rounded,
                    size: 64,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Study Group Finder',
                    style: AppTextStyles.h1,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isLogin
                        ? 'Sign in with your university account'
                        : 'Create your Addis Ababa University student profile',
                    style: AppTextStyles.bodySecondary,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),

                  // Mode Toggle
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        label: Text('Sign In'),
                        icon: Icon(Icons.login),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text('Register'),
                        icon: Icon(Icons.person_add_alt_1),
                      ),
                    ],
                    selected: {_isLogin},
                    onSelectionChanged: _submitting
                        ? null
                        : (set) {
                            setState(() {
                              _isLogin = set.first;
                              _authError = null;
                            });
                          },
                  ),
                  const SizedBox(height: 24),

                  // Extra Registration Fields
                  if (!_isLogin) ...[
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                        hintText: 'e.g. Tesnim Hussien',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _studentIdController,
                      decoration: const InputDecoration(
                        labelText: 'AAU Student ID',
                        prefixIcon: Icon(Icons.badge_outlined),
                        hintText: 'e.g. UGR/2799/16',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your AAU student ID';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedDepartment,
                      decoration: const InputDecoration(
                        labelText: 'Department',
                        prefixIcon: Icon(Icons.account_balance_outlined),
                      ),
                      items: _departments.map((dept) {
                        return DropdownMenuItem(
                          value: dept,
                          child: Text(dept, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: _submitting
                          ? null
                          : (val) {
                              if (val != null) {
                                setState(() => _selectedDepartment = val);
                              }
                            },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedYear,
                      decoration: const InputDecoration(
                        labelText: 'Year of Study',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      items: _years.map((year) {
                        return DropdownMenuItem(
                          value: year,
                          child: Text('Year $year'),
                        );
                      }).toList(),
                      onChanged: _submitting
                          ? null
                          : (val) {
                              if (val != null) {
                                setState(() => _selectedYear = val);
                              }
                            },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Email
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'University Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      hintText: 'student@aau.edu.et',
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!value.contains('@') || !value.contains('.')) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Show password'
                            : 'Hide password',
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Authentication Error
                  if (_authError != null) ...[
                    Text(
                      _authError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Submit Button
                  ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    child: Text(
                      _submitting
                          ? 'Please wait...'
                          : _isLogin
                          ? 'Sign In'
                          : 'Create Student Account',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Guest / Quick Access
                  OutlinedButton(
                    onPressed: _submitting ? null : () => context.go('/home'),
                    child: const Text('Explore as Guest Student'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
