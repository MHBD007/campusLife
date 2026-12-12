import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main`. Without it (unit tests) nothing is saved.
final dataStorageProvider = Provider<SharedPreferences?>((ref) => null);

/// Keeps the state of a controller on the device as JSON.
mixin Persisted<T> on Notifier<T> {
  String get storageKey;
  Object encode(T value);
  T decode(Object? json);

  /// The saved state, or [seed] on the first run. Call it from `build`.
  T restore(T Function() seed) {
    final storage = ref.watch(dataStorageProvider);
    listenSelf((_, next) {
      storage?.setString(storageKey, jsonEncode(encode(next)));
    });
    final saved = storage?.getString(storageKey);
    if (saved == null) return seed();
    try {
      return decode(jsonDecode(saved));
    } on Object {
      // Unreadable data, e.g. written by an older version.
      return seed();
    }
  }
}
