import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/rest_group_discovery_repository.dart';
import '../domain/group_discovery_repository.dart';
import '../domain/study_group.dart';
import 'course_filter_provider.dart';

final groupDiscoveryRepositoryProvider = Provider<GroupDiscoveryRepository>((
  ref,
) {
  final client = http.Client();
  ref.onDispose(client.close);

  const groupsUrl = String.fromEnvironment(
    'GROUPS_API_URL',
    defaultValue: 'http://127.0.0.1:8000/groups',
  );

  return RestGroupDiscoveryRepository(
    client: client,
    groupsEndpoint: Uri.parse(groupsUrl),
  );
});

final discoveredGroupsProvider = FutureProvider.autoDispose
    .family<List<StudyGroup>, String>((ref, course) {
      return ref
          .watch(groupDiscoveryRepositoryProvider)
          .findGroups(courseCode: course == allCoursesFilter ? null : course);
    });
