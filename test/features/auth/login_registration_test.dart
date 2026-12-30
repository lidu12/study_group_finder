import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/auth/presentation/auth_provider.dart';
import 'package:study_group_finder/features/auth/presentation/screens/login_registration_screen.dart';

class _RejectedLoginRepository extends Fake implements AuthRepository {
  @override
  Future<void> signIn({required String email, required String password}) async {
    throw const AuthFailure('The email or password is incorrect.');
  }
}

void main() {
  testWidgets('invalid sign-in inputs never reach the repository', (
    tester,
  ) async {
    final repository = _PendingLoginRepository();
    await _openLogin(tester, repository);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'invalid-email');
    await tester.enterText(fields.last, 'short');

    await _submitLogin(tester);
    await tester.pumpAndSettle();

    expect(repository.calls, 0);
    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('sign-in disables the submit action until the request ends', (
    tester,
  ) async {
    final repository = _PendingLoginRepository();
    await _openLogin(tester, repository);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'demo@example.test');
    await tester.enterText(fields.last, 'fixture-password');

    await _submitLogin(tester);
    await tester.pumpAndSettle();
    final pendingButton = find.widgetWithText(ElevatedButton, 'Please wait...');
    expect(tester.widget<ElevatedButton>(pendingButton).onPressed, isNull);
    expect(repository.calls, 1);

    repository.response.completeError(
      const AuthFailure('Test server is busy.'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Test server is busy.'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Sign In'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('failed sign-in shows an error and stays on login', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_RejectedLoginRepository()),
        ],
        child: const MaterialApp(home: LoginRegistrationScreen()),
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'demo@example.com',
    );

    await tester.enterText(find.byType(TextFormField).at(1), 'examplePassword');

    final signInButton = find.widgetWithText(ElevatedButton, 'Sign In');

    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(find.byType(LoginRegistrationScreen), findsOneWidget);

    expect(find.text('The email or password is incorrect.'), findsOneWidget);
  });

  test('AuthFormRules validates registration and sign-in fields', () {
    expect(AuthFormRules.departments, isNotEmpty);
    expect(AuthFormRules.studyYears, [1, 2, 3, 4, 5]);
    expect(
      AuthFormRules.validateFullName('  '),
      'Please enter your full name',
    );
    expect(AuthFormRules.validateFullName('Lidiya'), isNull);
    expect(
      AuthFormRules.validateStudentId(''),
      'Please enter your AAU student ID',
    );
    expect(AuthFormRules.validateStudentId('UGR/0001/16'), isNull);
    expect(
      AuthFormRules.validateEmail(' '),
      'Please enter your email address',
    );
    expect(
      AuthFormRules.validateEmail('invalid'),
      'Please enter a valid email address',
    );
    expect(AuthFormRules.validateEmail('demo@example.test'), isNull);
    expect(AuthFormRules.validatePassword(''), 'Please enter your password');
    expect(
      AuthFormRules.validatePassword('12345'),
      'Password must be at least 6 characters',
    );
    expect(AuthFormRules.validatePassword('123456'), isNull);
  });
}

Future<void> _openLogin(WidgetTester tester, AuthRepository repository) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: LoginRegistrationScreen()),
    ),
  );
}

Future<void> _submitLogin(WidgetTester tester) async {
  final button = find.widgetWithText(ElevatedButton, 'Sign In');
  await tester.ensureVisible(button);
  await tester.tap(button);
}

class _PendingLoginRepository extends Fake implements AuthRepository {
  final response = Completer<void>();
  int calls = 0;

  @override
  Future<void> signIn({required String email, required String password}) {
    calls++;
    return response.future;
  }
}
