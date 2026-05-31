import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/group.dart';
import '../models/item.dart';

/// Box grup. Wajib di-override di `main()` dengan box yang sudah dibuka,
/// karena membuka box bersifat async dan dilakukan sebelum `runApp`.
final groupsBoxProvider = Provider<Box<Group>>((ref) {
  throw UnimplementedError('groupsBoxProvider harus di-override di main()');
});

/// Box item. Lihat catatan pada [groupsBoxProvider].
final itemsBoxProvider = Provider<Box<Item>>((ref) {
  throw UnimplementedError('itemsBoxProvider harus di-override di main()');
});

/// Box preferensi aplikasi (key-value untuk dark mode, notifikasi, dll).
/// Lihat catatan pada [groupsBoxProvider].
final settingsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('settingsBoxProvider harus di-override di main()');
});
