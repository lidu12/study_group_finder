import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/core/mock_data/mock_seeds.dart';
import 'package:study_group_finder/core/router/app_router.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/auth/presentation/auth_provider.dart';
import 'package:study_group_finder/features/auth/presentation/screens/login_registration_screen.dart';
import 'package:study_group_finder/features/groups/domain/group_discovery_repository.dart';
import 'package:study_group_finder/features/groups/domain/study_group.dart';
import 'package:study_group_finder/features/groups/presentation/group_discovery_provider.dart';
import 'package:study_group_finder/features/groups/presentation/screens/find_groups_screen.dart';
import 'package:study_group_finder/features/groups/presentation/screens/home_screen.dart';
import 'package:study_group_finder/features/planner/presentation/screens/ai_planner_screen.dart';
import 'package:study_group_finder/features/profile/presentation/screens/profile_courses_screen.dart';
import 'package:study_group_finder/features/sessions/presentation/screens/create_session_screen.dart';
import 'package:study_group_finder/features/sessions/presentation/screens/session_details_screen.dart';
import 'package:study_group_finder/main.dart';

void main() {
  setUp(() {
    final platform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = platform);
  });

  const routes = <String, Type>{
    '/home': HomeScreen,
    '/find-groups': FindGroupsScreen,
    '/planner': AiPlannerScreen,
    '/profile': ProfileCoursesScreen,
    '/login': LoginRegistrationScreen,
    '/sessions/create': CreateSessionScreen,
    '/sessions/sess_001': SessionDetailsScreen,
  };

  for (final width in [360.0, 900.0]) {
    for (final route in routes.entries) {
      testWidgets(
        '${route.key} fits at ${width.toInt()} px with accessible controls',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 900);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final semantics = tester.ensureSemantics();
          try {
            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  authProvider.overrideWith(
                    (ref) => Stream<AuthAccount?>.value(null),
                  ),
                  groupDiscoveryRepositoryProvider.overrideWithValue(
                    _SampleGroupDiscoveryRepository(),
                  ),
                ],
                child: const StudyGroupFinderApp(),
              ),
            );
            appRouter.go(route.key);
            await tester.pumpAndSettle();

            expect(find.byType(route.value), findsOneWidget);
            expect(tester.takeException(), isNull);
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } finally {
            semantics.dispose();
          }
        },
      );
    }
  }
}

class _SampleGroupDiscoveryRepository implements GroupDiscoveryRepository {
  @override
  Future<List<StudyGroup>> findGroups({String? courseCode}) async => [
    for (final seed in MockSeeds.studyGroups)
      if (courseCode == null || seed['courseCode'] == courseCode)
        StudyGroup.fromSeed(seed),
  ];
}
