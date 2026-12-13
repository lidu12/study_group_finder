final class AuthAccount {
  const AuthAccount({required this.uid, required this.email});

  final String uid;
  final String email;
}

final class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;
}

abstract interface class AuthRepository {
  Stream<AuthAccount?> watchAccount();

  Future<void> register({required String email, required String password});

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();
}
