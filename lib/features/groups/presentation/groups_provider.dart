import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_activity_storage.dart';
import '../../profile/presentation/profile_provider.dart';
import '../data/in_memory_groups_repository.dart';
import '../data/local_groups_repository.dart';
import '../domain/study_group.dart';
import '../domain/groups_repository.dart';

final groupsRepositoryProvider = Provider<GroupsRepository>((ref) {
  final preferences = ref.watch(localActivityPreferencesProvider);
  final auth = ref.watch(profileAccountProvider);
  if (preferences == null || auth.isLoading || auth.hasError) {
    return InMemoryGroupsRepository();
  }
  final uid = auth.valueOrNull?.uid;
  return LocalGroupsRepository(
    preferences,
    uid == null ? 'guest' : 'user.$uid',
  );
});

final groupsProvider =
    StateNotifierProvider<GroupsController, List<StudyGroup>>((ref) {
      final account = ref.watch(profileAccountProvider);
      return GroupsController(
        ref.watch(groupsRepositoryProvider),
        canSave: !account.isLoading && !account.hasError,
        creatorName: () => ref.read(profileProvider).name,
      );
    });

final myStudyGroupsProvider = Provider<List<StudyGroup>>((ref) {
  return ref
      .watch(groupsProvider)
      .where((group) => group.isMember)
      .toList(growable: false);
});

final myStudyGroupsAsyncProvider = Provider<AsyncValue<List<StudyGroup>>>((ref) {
  final account = ref.watch(profileAccountProvider);
  if (account.isLoading) {
    return const AsyncValue.loading();
  }
  if (account.hasError) {
    return AsyncValue.error(
      account.error!,
      account.stackTrace ?? StackTrace.current,
    );
  }
  return AsyncValue.data(ref.watch(myStudyGroupsProvider));
});

// Drafted with OpenAI Codex. Team review pending.
class GroupsController extends StateNotifier<List<StudyGroup>> {
  GroupsController(
    this._repository, {
    required this._canSave,
    String Function()? creatorName,
  }) : _creatorName = creatorName ?? _defaultCreatorName,
       super(_repository.read());

  static String _defaultCreatorName() => 'Student';

  final GroupsRepository _repository;

  final bool _canSave;
  final String Function() _creatorName;
  final _writes = LocalWriteQueue();

  Future<void> _save(List<StudyGroup> value) async {
    if (!_canSave) {
      throw StateError(
        'Wait for your account to finish loading before saving.',
      );
    }
    await _repository.save(value);
    if (mounted) state = _repository.read();
  }

  Future<void> add(StudyGroup group) =>
      _writes.run(() => _save([group, ..._repository.read()]));

  Future<void> createGroup({
    required String name,
    required String courseCode,
    String description = '',
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Group name cannot be empty.');
    }
    final trimmedDescription = description.trim();
    return add(
      StudyGroup(
        id: '${StudyGroupDomain.localIdPrefix}${DateTime.now().microsecondsSinceEpoch}',
        name: trimmedName,
        courseCode: courseCode,
        courseName: 'Addis Ababa University Course',
        description: trimmedDescription.isNotEmpty
            ? trimmedDescription
            : 'Collaborative student study group for $courseCode.',
        creatorName: _creatorName(),
        memberCount: 1,
        isMember: true,
      ),
    );
  }

  Future<bool?> toggleMembership(String id, {StudyGroup? discovered}) {
    return _writes.run(() async {
      final groups = _repository.read();
      final saved = groups.where((group) => group.id == id).firstOrNull;
      final group = saved ?? discovered;
      if (group == null) return null;

      final updated = group.toggledMembership(discovered: discovered);
      await _save([
        if (saved == null) updated,
        for (final item in groups)
          if (item.id == id) updated else item,
      ]);
      return updated.isMember;
    });
  }
}
