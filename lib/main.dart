import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/storage/local_activity_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/profile/presentation/profile_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final useEmulators =
      appFlavor == 'development' ||
      (kIsWeb && const bool.fromEnvironment('USE_FIREBASE_EMULATORS'));

  if (useEmulators) {
    const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

    final host = emulatorHost.isNotEmpty
        ? emulatorHost
        : !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';

    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'demo-api-key',
          appId: '1:1234567890:web:abcdef123456',
          messagingSenderId: '1234567890',
          projectId: 'demo-study-group-finder',
        ),
      );
    } else {
      await Firebase.initializeApp(demoProjectId: 'demo-study-group-finder');
    }

    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8081);
  } else {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  final activityPreferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );

  runApp(
    ProviderScope(
      overrides: [
        localActivityPreferencesProvider.overrideWithValue(activityPreferences),
        profileAccountProvider.overrideWith((ref) => ref.watch(authProvider)),
      ],
      child: const StudyGroupFinderApp(),
    ),
  );
}

class StudyGroupFinderApp extends StatelessWidget {
  const StudyGroupFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Study Group Finder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
