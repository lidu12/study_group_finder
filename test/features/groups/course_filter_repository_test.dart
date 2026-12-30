import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/features/groups/data/shared_preferences_course_filter_repository.dart';
import 'package:study_group_finder/features/groups/presentation/course_filter_provider.dart';

void main() {
  setUp(() {
    final previousPlatform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() {
      SharedPreferencesAsyncPlatform.instance = previousPlatform;
    });
  });

  test('a new repository instance can read the saved course', () async {
    final repository = SharedPreferencesCourseFilterRepository(
      SharedPreferencesAsync(),
    );

    expect(await repository.loadSelectedCourse(), isNull);
    await repository.saveSelectedCourse('SEng3112');

    final reopenedRepository = SharedPreferencesCourseFilterRepository(
      SharedPreferencesAsync(),
    );
    expect(await reopenedRepository.loadSelectedCourse(), 'SEng3112');
  });

  test('a failed filter write preserves the saved course', () async {
    final storage = _FailingFilterPreferences();
    SharedPreferencesAsyncPlatform.instance = storage;
    final repository = SharedPreferencesCourseFilterRepository(
      SharedPreferencesAsync(),
    );
    await repository.saveSelectedCourse('SEng3112');
    storage.rejectWrites = true;

    await expectLater(
      repository.saveSelectedCourse('CS3101'),
      throwsStateError,
    );
    final reopened = SharedPreferencesCourseFilterRepository(
      SharedPreferencesAsync(),
    );
    expect(await reopened.loadSelectedCourse(), 'SEng3112');

    storage.rejectWrites = false;
    await reopened.saveSelectedCourse('CS3101');
    expect(await repository.loadSelectedCourse(), 'CS3101');
  });

  test('the provider starts with All when no course is saved', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(courseFilterProvider.future), allCoursesFilter);
  });

  test('a fresh provider restores the last selected course', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(courseFilterProvider.future);
    await container
        .read(courseFilterProvider.notifier)
        .selectCourse('SEng3112');
    expect(container.read(courseFilterProvider).valueOrNull, 'SEng3112');

    final reopenedContainer = ProviderContainer();
    addTearDown(reopenedContainer.dispose);

    expect(
      await reopenedContainer.read(courseFilterProvider.future),
      'SEng3112',
    );
  });
}

final class _FailingFilterPreferences extends InMemorySharedPreferencesAsync {
  _FailingFilterPreferences() : super.empty();

  bool rejectWrites = false;

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    if (rejectWrites) throw StateError('Test storage write failed');
    return super.setString(key, value, options);
  }
}
