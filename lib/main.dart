import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/hive_setup.dart';
import 'providers/box_providers.dart';
import 'screens/group_list_screen.dart';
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
      ],
      child: const KeperluanApp(),
    ),
  );
}

class KeperluanApp extends StatelessWidget {
  const KeperluanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keperluan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      // Navigasi antar layar dilakukan lewat Navigator.push dengan
      // MaterialPageRoute (type-safe karena tiap layar butuh argumen).
      home: const GroupListScreen(),
    );
  }
}
