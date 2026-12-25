import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localActivityPreferencesProvider = Provider<SharedPreferencesWithCache?>(
  (ref) => null,
);

/// Holds a small, versioned local snapshot for one feature and account.
class LocalActivityStorage<T> {
  LocalActivityStorage({
    required SharedPreferencesWithCache preferences,
    required String key,
    required T Function(Map<String, dynamic>) decode,
    required this._encode,
    required Iterable<T> initialValues,
  }) : _preferences = preferences,
       _key = key,
       _values = _restore(preferences, key, decode, initialValues);

  final SharedPreferencesWithCache _preferences;
  final String _key;
  final Map<String, Object?> Function(T) _encode;
  List<T> _values;

  List<T> read() => _values;

  Future<void> save(List<T> values) async {
    final snapshot = List<T>.unmodifiable(values);
    await _preferences.setString(
      _key,
      jsonEncode(snapshot.map(_encode).toList()),
    );
    _values = snapshot;
  }

  static List<T> _restore<T>(
    SharedPreferencesWithCache preferences,
    String key,
    T Function(Map<String, dynamic>) decode,
    Iterable<T> initialValues,
  ) {
    try {
      final json = preferences.getString(key);
      if (json != null) {
        final entries = jsonDecode(json) as List<dynamic>;
        return List<T>.unmodifiable(
          entries.map((entry) => decode(entry as Map<String, dynamic>)),
        );
      }
    } on FormatException {
      // A damaged local snapshot can be rebuilt from the demo data.
    } on TypeError {
      // A snapshot with an unexpected shape can also be rebuilt.
    }
    return List<T>.unmodifiable(initialValues);
  }
}

/// Calculates each mutation after the preceding save completes.
class LocalWriteQueue {
  Future<void> _pending = Future<void>.value();

  Future<T> run<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
