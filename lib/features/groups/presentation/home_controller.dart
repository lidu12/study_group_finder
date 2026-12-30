import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_repository.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../profile/domain/student_profile.dart';
import '../../profile/presentation/profile_provider.dart';
import '../../sessions/domain/study_session.dart';
import '../../sessions/presentation/sessions_provider.dart';
import '../domain/study_group.dart';
import 'groups_provider.dart';

class HomeState {
  const HomeState({
    required this.greeting,
    required this.subtitle,
    required this.myGroups,
    required this.upcomingSessions,
  });

  final String greeting;
  final String subtitle;
  final AsyncValue<List<StudyGroup>> myGroups;
  final AsyncValue<List<StudySession>> upcomingSessions;
}

String buildHomeGreeting({
  required AuthAccount? account,
  required StudentProfile profile,
}) {
  return account == null
      ? 'Welcome, Guest!'
      : 'Welcome back, ${profile.name}!';
}

final homeStateProvider = Provider.autoDispose<HomeState>((ref) {
  final profile = ref.watch(profileProvider);
  final account = ref.watch(profileAccountProvider).valueOrNull;
  final myGroups = ref.watch(myStudyGroupsAsyncProvider);
  final upcomingSessions = ref.watch(upcomingSessionsProvider);

  return HomeState(
    greeting: buildHomeGreeting(account: account, profile: profile),
    subtitle: '${profile.department} • Year ${profile.yearOfStudy}',
    myGroups: myGroups,
    upcomingSessions: upcomingSessions,
  );
});

final homeControllerProvider = Provider.autoDispose<HomeController>(
  HomeController.new,
);

class HomeController {
  HomeController(this._ref);

  final Ref _ref;

  void retryGroups() => _ref.invalidate(authProvider);

  void retrySessions() => _ref.invalidate(authProvider);
}
