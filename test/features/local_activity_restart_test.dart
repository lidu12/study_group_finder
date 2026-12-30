import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/core/storage/local_activity_storage.dart';
import 'package:study_group_finder/features/auth/domain/auth_repository.dart';
import 'package:study_group_finder/features/groups/domain/study_group.dart';
import 'package:study_group_finder/features/groups/presentation/groups_provider.dart';
import 'package:study_group_finder/features/profile/presentation/profile_provider.dart';
import 'package:study_group_finder/features/sessions/presentation/sessions_provider.dart';

Future<ProviderContainer> openApp({String? uid}) async {
  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  final container = ProviderContainer(
    overrides: [
      localActivityPreferencesProvider.overrideWithValue(preferences),
      profileAccountProvider.overrideWithValue(
        AsyncData<AuthAccount?>(
          uid == null
              ? null
              : AuthAccount(uid: uid, email: '$uid@example.test'),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() {
    final platform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = platform);
  });

  test(
    'activity cannot be saved before the account finishes loading',
    () async {
      final preferences = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(),
      );
      final container = ProviderContainer(
        overrides: [
          localActivityPreferencesProvider.overrideWithValue(preferences),
          profileAccountProvider.overrideWithValue(
            const AsyncLoading<AuthAccount?>(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final group = container.read(groupsProvider).first;
      await expectLater(
        container.read(groupsProvider.notifier).toggleMembership(group.id),
        throwsStateError,
      );
      expect(container.read(groupsProvider).first, group);

      final session = container.read(sessionsProvider).first;
      await expectLater(
        container
            .read(sessionsProvider.notifier)
            .add(session.copyWith(id: 'unassigned-session')),
        throwsStateError,
      );
      expect(container.read(sessionsProvider).first, session);
    },
  );

  test(
    'group membership survives reopening and stays with its account',
    () async {
      const group = StudyGroup(
        id: 'remote-group',
        name: 'Remote study group',
        courseCode: 'CS3101',
        courseName: 'Operating Systems',
        description: 'Practice exercises',
        creatorName: 'Demo organizer',
        memberCount: 3,
        isMember: false,
      );
      final first = await openApp(uid: 'student-a');
      await first
          .read(groupsProvider.notifier)
          .toggleMembership(group.id, discovered: group);

      final reopened = await openApp(uid: 'student-a');
      final restored = reopened
          .read(groupsProvider)
          .singleWhere((item) => item.id == group.id);
      expect(restored, group.copyWith(isMember: true, memberCount: 4));
      final other = await openApp(uid: 'student-b');
      expect(
        other.read(groupsProvider).any((item) => item.id == group.id),
        isFalse,
      );
      final guest = await openApp();
      expect(
        guest.read(groupsProvider).any((item) => item.id == group.id),
        isFalse,
      );

      await reopened.read(groupsProvider.notifier).toggleMembership(group.id);
      final afterLeaving = await openApp(uid: 'student-a');
      expect(
        afterLeaving
            .read(groupsProvider)
            .singleWhere((item) => item.id == group.id),
        group,
      );
    },
  );

  test('a failed group save preserves membership and can be retried', () async {
    final storage = _FailingPreferences();
    SharedPreferencesAsyncPlatform.instance = storage;
    final app = await openApp();
    final group = app.read(groupsProvider).first;
    final controller = app.read(groupsProvider.notifier);

    storage.rejectWrites = true;
    await expectLater(controller.toggleMembership(group.id), throwsStateError);
    expect(app.read(groupsProvider).first, group);

    storage.rejectWrites = false;
    await controller.toggleMembership(group.id);
    final reopened = await openApp();
    expect(reopened.read(groupsProvider).first.isMember, !group.isMember);
  });

  test('a failed session save preserves the list and can be retried', () async {
    final storage = _FailingPreferences();
    SharedPreferencesAsyncPlatform.instance = storage;
    final app = await openApp();
    final previous = app.read(sessionsProvider);
    final session = previous.first.copyWith(id: 'retry-session');
    final controller = app.read(sessionsProvider.notifier);

    storage.rejectWrites = true;
    await expectLater(controller.add(session), throwsStateError);
    expect(app.read(sessionsProvider), previous);

    storage.rejectWrites = false;
    await controller.add(session);
    final reopened = await openApp();
    expect(reopened.read(sessionsProvider).first, session);
  });

  test('created sessions and RSVP changes survive reopening', () async {
    final first = await openApp(uid: 'student-a');
    final session = first
        .read(sessionsProvider)
        .first
        .copyWith(
          id: 'created-session',
          topic: 'Persisted session',
          memberNames: const [],
          isJoined: false,
          maxParticipants: 1,
          latitude: 9.0353,
          longitude: 38.7628,
        );
    final controller = first.read(sessionsProvider.notifier);
    final create = controller.add(session);
    final join = controller.toggleRsvp(session.id, 'Demo student');
    await create;
    expect(await join, isTrue);

    final reopened = await openApp(uid: 'student-a');
    final restored = reopened
        .read(sessionsProvider)
        .singleWhere((item) => item.id == session.id);
    expect(
      restored,
      session.copyWith(isJoined: true, memberNames: ['Demo student']),
    );
    final secondAccount = await openApp(uid: 'student-b');
    expect(
      secondAccount.read(sessionsProvider).any((item) => item.id == session.id),
      isFalse,
    );

    expect(
      await reopened
          .read(sessionsProvider.notifier)
          .toggleRsvp(session.id, 'Demo student'),
      isFalse,
    );
    final afterLeaving = await openApp(uid: 'student-a');
    expect(
      afterLeaving
          .read(sessionsProvider)
          .singleWhere((item) => item.id == session.id),
      session,
    );
  });
}

final class _FailingPreferences extends InMemorySharedPreferencesAsync {
  _FailingPreferences() : super.empty();

  bool rejectWrites = false;

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    if (rejectWrites) throw StateError('Storage write refused');
    return super.setString(key, value, options);
  }
}
