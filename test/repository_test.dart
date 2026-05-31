import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:keperluan/models/group.dart';
import 'package:keperluan/models/item.dart';
import 'package:keperluan/repositories/group_repository.dart';
import 'package:keperluan/repositories/item_repository.dart';

void main() {
  late Directory tempDir;
  late Box<Group> groupsBox;
  late Box<Item> itemsBox;
  late GroupRepository groupRepo;
  late ItemRepository itemRepo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('keperluan_repo_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(GroupAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ItemAdapter());
    groupsBox = await Hive.openBox<Group>('groups');
    itemsBox = await Hive.openBox<Item>('items');
    itemRepo = ItemRepository(itemsBox);
    groupRepo = GroupRepository(groupsBox, itemRepo);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test('hapus grup ikut menghapus semua itemnya (cascade)', () async {
    final g = Group(id: 'g1', title: 'Grup', createdAt: DateTime(2026));
    await groupRepo.add(g);
    await itemRepo.add(const Item(id: 'i1', groupId: 'g1', name: 'A', cost: 10));
    await itemRepo.add(const Item(id: 'i2', groupId: 'g1', name: 'B'));
    // Item milik grup lain harus tetap ada.
    await itemRepo.add(const Item(id: 'i3', groupId: 'g2', name: 'C', cost: 5));

    await groupRepo.delete('g1');

    expect(groupRepo.getById('g1'), isNull);
    expect(itemRepo.getByGroup('g1'), isEmpty);
    expect(itemRepo.getById('i3'), isNotNull);
  });

  test('nextSortOrder menaruh item baru di akhir', () async {
    expect(itemRepo.nextSortOrder('g1'), 0);
    await itemRepo
        .add(const Item(id: 'i1', groupId: 'g1', name: 'A', sortOrder: 0));
    await itemRepo
        .add(const Item(id: 'i2', groupId: 'g1', name: 'B', sortOrder: 1));
    expect(itemRepo.nextSortOrder('g1'), 2);
  });

  test('getByGroup terurut sesuai sortOrder', () async {
    await itemRepo
        .add(const Item(id: 'i1', groupId: 'g1', name: 'kedua', sortOrder: 1));
    await itemRepo
        .add(const Item(id: 'i2', groupId: 'g1', name: 'pertama', sortOrder: 0));
    final items = itemRepo.getByGroup('g1');
    expect(items.map((e) => e.name), ['pertama', 'kedua']);
  });
}
