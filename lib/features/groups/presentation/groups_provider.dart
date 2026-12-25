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
      );
    });

// Drafted with OpenAI Codex. Team review pending.
class GroupsController extends StateNotifier<List<StudyGroup>> {
  GroupsController(this._repository, {required this._canSave})
    : super(_repository.read());

  final GroupsRepository _repository;

  final bool _canSave;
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

  Future<bool?> toggleMembership(String id, {StudyGroup? discovered}) {
    return _writes.run(() async {
      final groups = _repository.read();
      final saved = groups.where((group) => group.id == id).firstOrNull;
      final group = saved ?? discovered;
      if (group == null) return null;

      final isMember = !group.isMember;
      final updated = (discovered ?? group).copyWith(
        isMember: isMember,
        memberCount: group.memberCount + (isMember ? 1 : -1),
      );
      await _save([
        if (saved == null) updated,
        for (final item in groups)
          if (item.id == id) updated else item,
      ]);
      return isMember;
    });
  }
}
