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
}
