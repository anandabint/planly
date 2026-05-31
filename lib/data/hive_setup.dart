import 'package:hive_flutter/hive_flutter.dart';

import '../models/group.dart';
import '../models/item.dart';

/// Nama box untuk grup keperluan.
const String groupsBoxName = 'groups';

/// Nama box untuk item keperluan.
const String itemsBoxName = 'items';

/// Nama box untuk preferensi aplikasi (dark mode, notifikasi, dll).
const String settingsBoxName = 'settings';

/// Inisialisasi Hive: registrasi adapter dan buka semua box.
///
/// Dipanggil sekali di [main] sebelum `runApp`. Mengembalikan box yang sudah
/// terbuka supaya bisa di-inject ke Riverpod lewat override provider.
Future<({Box<Group> groups, Box<Item> items, Box settings})> initHive() async {
  await Hive.initFlutter();

  // typeId harus konsisten dengan anotasi @HiveType di model.
  Hive.registerAdapter(GroupAdapter()); // typeId 0
  Hive.registerAdapter(ItemAdapter()); // typeId 1

  final groups = await Hive.openBox<Group>(groupsBoxName);
  final items = await Hive.openBox<Item>(itemsBoxName);
  // Box preferensi: nilai primitif (bool/int) tanpa adapter khusus.
  final settings = await Hive.openBox(settingsBoxName);

  return (groups: groups, items: items, settings: settings);
}
