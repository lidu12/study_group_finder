import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/features/groups/domain/group_discovery_repository.dart';
import 'package:study_group_finder/features/groups/domain/study_group.dart';
import 'package:study_group_finder/features/groups/presentation/group_discovery_provider.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/auth/presentation/auth_provider.dart';
import 'package:study_group_finder/main.dart';

class _EmptyGroupDiscoveryRepository implements GroupDiscoveryRepository {
  @override
  Future<List<StudyGroup>> findGroups({String? courseCode}) async => [];
}

void main() {
  setUp(() {
    final previousPlatform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() {
      SharedPreferencesAsyncPlatform.instance = previousPlatform;
    });
  });

  testWidgets('App launches on Home screen and navigation tabs exist', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StudyGroupFinderApp()));
    await tester.pumpAndSettle();

    // Verify AppBar on Home Screen
    expect(find.text('Study Group Finder'), findsOneWidget);
    expect(find.text('Welcome, Guest!'), findsOneWidget);

    // Verify 4 Bottom Navigation Bar destinations exist
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Find Groups'), findsOneWidget);
    expect(find.text('AI Planner'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Verify Section Headers on Home
    expect(find.text('My Study Groups'), findsOneWidget);
    expect(find.text('Upcoming Sessions'), findsOneWidget);
  });

  testWidgets('Guests see a sign-in prompt on Profile', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) => Stream<AuthAccount?>.value(null)),
        ],
        child: const StudyGroupFinderApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to view your profile.'), findsOneWidget);
    expect(find.text('Enrolled Courses'), findsNothing);
    expect(find.text('Weekly Availability'), findsNothing);
    expect(find.textContaining('ID: '), findsNothing);
  });

  testWidgets('Navigation switches tabs to AI Planner and Find Groups', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          groupDiscoveryRepositoryProvider.overrideWithValue(
            _EmptyGroupDiscoveryRepository(),
          ),
        ],
        child: const StudyGroupFinderApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap "AI Planner" tab
    await tester.tap(find.text('AI Planner'));
    await tester.pumpAndSettle();

    // Verify AI Planner screen is rendered
    expect(find.text('Generate Study Plan'), findsOneWidget);
    expect(find.text('Available Study Time'), findsOneWidget);

    // Tap "Find Groups" tab
    await tester.tap(find.text('Find Groups'));
    await tester.pumpAndSettle();

    // Verify Find Groups screen is rendered
    expect(find.text('Find Study Groups'), findsOneWidget);
    expect(
      find.text('No study groups found matching your search.'),
      findsOneWidget,
    );
  });
}
