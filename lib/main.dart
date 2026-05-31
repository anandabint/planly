import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'controllers/settings_controller.dart';
import 'data/hive_setup.dart';
import 'providers/box_providers.dart';
import 'screens/main_shell.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final boxes = await initHive();
  await NotificationService.init();

  runApp(
    ProviderScope(
      overrides: [
        // Inject box yang sudah dibuka ke provider yang berbasis sinkron.
        groupsBoxProvider.overrideWithValue(boxes.groups),
        itemsBoxProvider.overrideWithValue(boxes.items),
        settingsBoxProvider.overrideWithValue(boxes.settings),
      ],
      child: const PlanlyApp(),
    ),
  );
}

class PlanlyApp extends ConsumerWidget {
  const PlanlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dengarkan hanya darkMode agar tema ikut berubah saat toggle diubah.
    final darkMode =
        ref.watch(settingsControllerProvider.select((s) => s.darkMode));

    return MaterialApp(
      title: 'Planly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      // Shell utama dengan bottom navigation; tab default = Groups.
      home: const MainShell(),
    );
  }
}
