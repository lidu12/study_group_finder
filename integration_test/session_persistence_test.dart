import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_group_finder/core/storage/local_activity_storage.dart';
import 'package:study_group_finder/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a published session is still on Home after reopening', (
    tester,
  ) async {
    final savedPlatform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = savedPlatform);
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _openApp(tester);
    await _tapVisible(tester, find.text('Create Session'));

    const topic = 'Integration test study session';
    const place = 'Campus Library';
    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.first);
    await tester.enterText(fields.first, topic);
    await tester.ensureVisible(fields.last);
    await tester.enterText(fields.last, place);
    await _tapVisible(tester, find.text('Publish Study Session'));

    expect(find.text('Upcoming Sessions'), findsOneWidget);
    expect(find.text('$topic (Joined)'), findsOneWidget);
    expect(find.text(place), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _openApp(tester);

    expect(find.text('$topic (Joined)'), findsOneWidget);
    expect(find.text(place), findsOneWidget);
  });
}

Future<void> _openApp(WidgetTester tester) async {
  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localActivityPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const StudyGroupFinderApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}
