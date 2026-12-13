import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/notifications/reminder_sync.dart';
import 'core/settings/settings_controller.dart';
import 'data/persisted.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        dataStorageProvider.overrideWithValue(prefs),
      ],
      child: const ReminderSync(child: CampusLifeApp()),
    ),
  );
}
