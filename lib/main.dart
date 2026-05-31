import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/hive_setup.dart';
import 'providers/box_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final boxes = await initHive();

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
      // TODO: ganti dengan layar Daftar Grup setelah UI dibuat.
      home: const _StartupPlaceholder(),
    );
  }
}

/// Placeholder sementara sampai layar Daftar Grup dibuat.
class _StartupPlaceholder extends StatelessWidget {
  const _StartupPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keperluan')),
      body: const Center(
        child: Text('Hive + Riverpod siap. Layar menyusul.'),
      ),
    );
  }
}
