import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_group_finder/features/auth/data/firebase_auth_repository.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';

class _DemoUser extends Fake implements User {
  @override
  String get uid => 'demo-uid';

  @override
  String get email => 'student@example.test';
}

class _Credential extends Fake implements UserCredential {}

class _FirebaseAuth extends Fake implements FirebaseAuth {
  User? user;
  String? enteredEmail;
  FirebaseAuthException? signInFailure;

  @override
  Stream<User?> authStateChanges() => Stream<User?>.value(user);

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    enteredEmail = email;
    if (signInFailure case final error?) throw error;
    user = _DemoUser();
    return _Credential();
  }

  @override
  Future<void> signOut() async {
    user = null;
  }
}

void main() {
  test(
    'sign-in uses Firebase and maps the user to the domain account',
    () async {
      final auth = _FirebaseAuth();
      final AuthRepository repository = FirebaseAuthRepository(auth);
      await repository.signIn(
        email: 'student@example.test',
        password: 'demo-password',
      );

      expect(auth.enteredEmail, 'student@example.test');
      final account = await repository.watchAccount().first;
      expect(account?.uid, 'demo-uid');
      expect(account?.email, 'student@example.test');
    },
  );

  test('invalid credentials produce a user-facing repository error', () async {
    final auth = _FirebaseAuth()
      ..signInFailure = FirebaseAuthException(code: 'invalid-credential');
    final repository = FirebaseAuthRepository(auth);
    await expectLater(
      repository.signIn(
        email: 'student@example.test',
        password: 'demo-password',
      ),
      throwsA(
        isA<AuthFailure>().having(
          (failure) => failure.message,
          'message',
          'The email or password is incorrect.',
        ),
      ),
    );
  });

  test('sign-out clears the account exposed by the repository', () async {
    final auth = _FirebaseAuth()..user = _DemoUser();
    final repository = FirebaseAuthRepository(auth);
    await repository.signOut();
    expect(await repository.watchAccount().first, isNull);
  });
}
