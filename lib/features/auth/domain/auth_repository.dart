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

abstract final class AuthFormRules {
  static const List<String> departments = [
    'Software Engineering',
    'Computer Science',
    'Electrical & Computer Engineering',
    'Biomedical Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
  ];

  static const List<int> studyYears = [1, 2, 3, 4, 5];
  static const String defaultDepartment = 'Software Engineering';
  static const int defaultStudyYear = 3;
  static const int minPasswordLength = 6;

  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    return null;
  }

  static String? validateStudentId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your AAU student ID';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }
    if (!value.contains('@') || !value.contains('.')) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }
}
