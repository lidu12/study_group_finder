import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/core/router/app_router.dart';
import 'package:study_group_finder/core/storage/local_activity_storage.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/auth/presentation/auth_provider.dart';
import 'package:study_group_finder/features/groups/data/rest_group_discovery_repository.dart';
import 'package:study_group_finder/features/groups/presentation/group_discovery_provider.dart';
import 'package:study_group_finder/features/planner/data/rest_planner_repository.dart';
import 'package:study_group_finder/features/planner/presentation/controllers/planner_controller.dart';
import 'package:study_group_finder/features/profile/domain/remote_profile_repository.dart';
import 'package:study_group_finder/features/profile/domain/student_profile.dart';
import 'package:study_group_finder/features/profile/presentation/profile_provider.dart';
import 'package:study_group_finder/features/sessions/presentation/sessions_provider.dart';
import 'package:study_group_finder/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final platform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = platform);
  });

  testWidgets('registration creates the student profile and opens Home', (
    tester,
  ) async {
    const account = AuthAccount(uid: 'new-student', email: 'new@example.test');
    final auth = _TestAuthRepository(account);
    final profiles = _TestProfileRepository(null);
    addTearDown(auth.close);
    addTearDown(profiles.close);
    await _openApp(tester, [
      authRepositoryProvider.overrideWithValue(auth),
      profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
      remoteProfileRepositoryProvider.overrideWithValue(profiles),
    ]);

    appRouter.go('/login');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Register'));
    final fields = find.byType(TextFormField);
    const values = [
      'New Test Student',
      'DEMO/010',
      'new@example.test',
      'fixture-password',
    ];
    for (var index = 0; index < values.length; index++) {
      await tester.ensureVisible(fields.at(index));
      await tester.enterText(fields.at(index), values[index]);
    }
    await _tap(
      tester,
      find.widgetWithText(ElevatedButton, 'Create Student Account'),
    );

    expect(find.text('Upcoming Sessions'), findsOneWidget);
    expect(auth.registrationEmail, account.email);
    expect(profiles.saved?.name, 'New Test Student');
    expect(profiles.saved?.studentId, 'DEMO/010');
    await _tap(tester, find.text('Profile'));
    expect(find.text('New Test Student'), findsOneWidget);
  });

  testWidgets('sign-in opens Home and the account can edit its saved courses', (
    tester,
  ) async {
    const account = AuthAccount(
      uid: 'flow-student',
      email: 'flow@example.test',
    );
    final auth = _TestAuthRepository(account);
    addTearDown(auth.close);
    final profiles = _TestProfileRepository(
      const StudentProfile(
        name: 'Integration Student',
        email: 'flow@example.test',
        department: 'Software Engineering',
        yearOfStudy: 3,
        enrolledCourseIds: {},
        availability: [],
      ),
    );
    addTearDown(profiles.close);
    await _openApp(tester, [
      authRepositoryProvider.overrideWithValue(auth),
      profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
      remoteProfileRepositoryProvider.overrideWithValue(profiles),
    ]);

    appRouter.go('/login');
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, account.email);
    await tester.enterText(fields.last, 'fixture-password');
    await _tap(tester, find.widgetWithText(ElevatedButton, 'Sign In'));
    expect(find.text('Upcoming Sessions'), findsOneWidget);
    expect(auth.signInEmail, account.email);

    await _tap(tester, find.text('Profile'));
    expect(find.text('Integration Student'), findsOneWidget);
    expect(find.text('0 Selected'), findsOneWidget);
    await _tap(
      tester,
      find.widgetWithText(
        FilterChip,
        'SEng3112 - Mobile Application Development',
      ),
    );
    expect(find.text('1 Selected'), findsOneWidget);
    expect(profiles.saved?.enrolledCourseIds, {'course_01'});
  });

  testWidgets('a student can add and remove a weekly availability slot', (
    tester,
  ) async {
    const account = AuthAccount(
      uid: 'availability-student',
      email: 'schedule@example.test',
    );
    final auth = _TestAuthRepository(account);
    addTearDown(auth.close);
    final profiles = _TestProfileRepository(
      const StudentProfile(
        name: 'Availability Student',
        email: 'schedule@example.test',
        department: 'Software Engineering',
        yearOfStudy: 3,
        enrolledCourseIds: {},
        availability: [],
      ),
    );
    addTearDown(profiles.close);
    await auth.signIn(email: account.email, password: 'fixture-password');
    await _openApp(tester, [
      authRepositoryProvider.overrideWithValue(auth),
      profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
      remoteProfileRepositoryProvider.overrideWithValue(profiles),
    ]);

    await _tap(tester, find.text('Profile'));
    expect(
      find.textContaining('No availability slots added yet'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Add Slot'));
    await _tap(tester, find.text('Add Time Slot'));

    expect(profiles.saved?.availability.single.dayOfWeek, 'Monday');
    expect(find.textContaining('Monday:'), findsOneWidget);

    await _tap(tester, find.byTooltip('Remove slot'));
    expect(profiles.saved?.availability, isEmpty);
    expect(
      find.textContaining('No availability slots added yet'),
      findsOneWidget,
    );
  });

  testWidgets('Find Groups filters REST results by the selected course', (
    tester,
  ) async {
    final requests = <String?>[];
    final client = MockClient((request) async {
      final course = request.url.queryParameters['course_code'];
      requests.add(course);
      return http.Response(
        jsonEncode([
          if (course == null || course == 'SEng3112')
            _group('flutter', 'Flutter practice', 'SEng3112'),
          if (course == null || course == 'CS3101')
            _group('os', 'Operating systems practice', 'CS3101'),
        ]),
        200,
      );
    });
    addTearDown(client.close);
    await _openApp(tester, [
      sessionClockProvider.overrideWithValue(() => DateTime(2026, 11, 1)),
      groupDiscoveryRepositoryProvider.overrideWithValue(
        RestGroupDiscoveryRepository(
          client: client,
          groupsEndpoint: Uri.parse('https://example.test/groups'),
        ),
      ),
    ]);

    await _tap(tester, find.text('Find Groups'));
    expect(find.text('Flutter practice'), findsOneWidget);
    expect(find.text('Operating systems practice'), findsOneWidget);

    await _tap(tester, find.widgetWithText(FilterChip, 'CS3101'));
    expect(find.text('Operating systems practice'), findsOneWidget);
    expect(find.text('Flutter practice'), findsNothing);
    expect(requests, [null, 'CS3101']);
  });

  testWidgets('RSVP changes appear on Session Details and Home', (
    tester,
  ) async {
    final client = MockClient((_) async => http.Response('[]', 200));
    addTearDown(client.close);
    await _openApp(tester, [
      sessionClockProvider.overrideWithValue(() => DateTime(2026, 11, 1)),
      groupDiscoveryRepositoryProvider.overrideWithValue(
        RestGroupDiscoveryRepository(
          client: client,
          groupsEndpoint: Uri.parse('https://example.test/groups'),
        ),
      ),
    ]);
    await _tap(tester, find.text('Find Groups'));
    await _tap(tester, find.text('Home'));
    const topic = 'CPU Scheduling Exam Preparation';

    await _tap(tester, find.text(topic));
    expect(find.text('2 Confirmed'), findsOneWidget);
    await _tap(tester, find.text('Join Study Session (RSVP)'));
    expect(find.text('3 Confirmed'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('$topic (Joined)'));
    await _tap(tester, find.text('Leave Study Session'));
    expect(find.text('2 Confirmed'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(topic), findsOneWidget);
    expect(find.text('$topic (Joined)'), findsNothing);
  });

  testWidgets(
    'the planner sends data only after consent and displays the REST agenda',
    (tester) async {
      final requests = <Map<String, dynamic>>[];
      final client = MockClient((request) async {
        final data = jsonDecode(request.body) as Map<String, dynamic>;
        requests.add(data);
        return http.Response(
          jsonEncode({
            'items': [
              {
                'order': 1,
                'durationMinutes': ((data['hours'] as num) * 60).round(),
                'title': 'Practice route navigation',
                'description': 'Build and open two screens.',
                'isBreak': false,
              },
            ],
          }),
          200,
        );
      });
      addTearDown(client.close);
      await _openApp(tester, [
        plannerRepositoryProvider.overrideWithValue(
          RestPlannerRepository(
            client,
            Uri.parse('https://example.test/study-plans'),
          ),
        ),
      ]);

      await _tap(tester, find.text('AI Planner'));
      await tester.enterText(find.byType(TextField), 'Flutter navigation');
      final generate = find.text('Generate Study Plan');
      await _tap(tester, generate);
      expect(find.text('Generate an AI study plan?'), findsOneWidget);
      expect(find.textContaining('Google Gemini'), findsOneWidget);
      await _tap(tester, find.text('Cancel'));
      expect(requests, isEmpty);

      await _tap(tester, generate);
      await _tap(tester, find.text('Generate plan'));
      expect(requests.single['topic'], 'Flutter navigation');
      expect(find.text('Generated Agenda'), findsOneWidget);
      expect(find.text('Practice route navigation'), findsOneWidget);
    },
  );
}

Future<void> _openApp(WidgetTester tester, List<Override> overrides) async {
  await tester.binding.setSurfaceSize(const Size(800, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localActivityPreferencesProvider.overrideWithValue(preferences),
        ...overrides,
      ],
      child: const StudyGroupFinderApp(),
    ),
  );
  appRouter.go('/home');
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Map<String, Object> _group(String id, String name, String course) => {
  'id': id,
  'name': name,
  'courseCode': course,
  'courseName': 'Demo course',
  'description': 'Practice course topics.',
  'creatorName': 'Demo Organizer',
  'memberCount': 2,
};

class _TestAuthRepository extends Fake implements AuthRepository {
  _TestAuthRepository(this.account);

  final AuthAccount account;
  final _changes = StreamController<AuthAccount?>.broadcast();
  AuthAccount? _signedIn;
  String? signInEmail;
  String? registrationEmail;

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    registrationEmail = email;
    _signedIn = account;
    _changes.add(account);
  }

  @override
  Stream<AuthAccount?> watchAccount() async* {
    yield _signedIn;
    yield* _changes.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInEmail = email;
    _signedIn = account;
    _changes.add(account);
  }

  void close() => unawaited(_changes.close());
}

class _TestProfileRepository extends Fake implements RemoteProfileRepository {
  _TestProfileRepository(this.saved);

  StudentProfile? saved;

  @override
  Future<void> createIfMissing(String uid, StudentProfile profile) async {
    if (saved == null) {
      saved = profile;
      _changes.add(profile);
    }
  }

  final _changes = StreamController<StudentProfile?>.broadcast();

  @override
  Stream<StudentProfile?> watchProfile(String uid) async* {
    yield saved;
    yield* _changes.stream;
  }

  @override
  Future<void> updateProfile(String uid, ProfileChange change) async {
    final profile = saved;
    if (profile == null) throw StateError('Profile is missing');
    saved = change(profile);
    _changes.add(saved);
  }

  void close() => unawaited(_changes.close());
}
