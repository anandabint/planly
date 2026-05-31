import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:keperluan/main.dart';
import 'package:keperluan/models/group.dart';
import 'package:keperluan/models/item.dart';
import 'package:keperluan/providers/box_providers.dart';

void main() {
  late Directory tempDir;
  late Box<Group> groupsBox;
  late Box<Item> itemsBox;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('keperluan_widget_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(GroupAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ItemAdapter());
    groupsBox = await Hive.openBox<Group>('groups');
    itemsBox = await Hive.openBox<Item>('items');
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
        ],
        child: const KeperluanApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Keperluan'), findsOneWidget);
    expect(find.textContaining('Belum ada grup'), findsOneWidget);
  });
}
