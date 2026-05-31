import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:planly/main.dart';
import 'package:planly/models/group.dart';
import 'package:planly/models/item.dart';
import 'package:planly/providers/box_providers.dart';

void main() {
  late Directory tempDir;
  late Box<Group> groupsBox;
  late Box<Item> itemsBox;
  late Box settingsBox;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('planly_widget_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(GroupAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ItemAdapter());
    groupsBox = await Hive.openBox<Group>('groups');
    itemsBox = await Hive.openBox<Item>('items');
    settingsBox = await Hive.openBox('settings');
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  testWidgets('GroupListScreen menampilkan empty state saat belum ada grup',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          groupsBoxProvider.overrideWithValue(groupsBox),
          itemsBoxProvider.overrideWithValue(itemsBox),
          settingsBoxProvider.overrideWithValue(settingsBox),
        ],
        child: const PlanlyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Planly'), findsOneWidget);
    expect(find.textContaining('Belum ada grup'), findsOneWidget);

    // Lepas widget agar Timer.periodic di header dibatalkan (hindari
    // "Timer is still pending" saat test selesai).
    await tester.pumpWidget(const SizedBox());
  });
}
