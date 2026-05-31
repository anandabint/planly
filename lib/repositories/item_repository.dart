import 'package:hive/hive.dart';

import '../models/item.dart';
import '../services/notification_service.dart';

/// Akses CRUD untuk [Item] di Hive. Disimpan dengan key = [Item.id].
class ItemRepository {
  ItemRepository(this._box);

  final Box<Item> _box;

  /// Semua item milik sebuah grup, terurut sesuai [Item.sortOrder].
  List<Item> getByGroup(String groupId) {
    final items = _box.values.where((i) => i.groupId == groupId).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return items;
  }

  /// Ambil satu item berdasarkan id, atau null jika tidak ada.
  Item? getById(String id) => _box.get(id);

  /// Tambah item baru. Sekaligus menjadwalkan pengingat sesuai tenggat/flag.
  Future<void> add(Item item) async {
    await _box.put(item.id, item);
    await NotificationService.scheduleItemReminders(item);
  }

  /// Perbarui item yang sudah ada (key sama = ditimpa). Pengingat dijadwalkan
  /// ulang agar perubahan tanggal/flag tercermin.
  Future<void> update(Item item) async {
    await _box.put(item.id, item);
    await NotificationService.scheduleItemReminders(item);
  }

  /// Hapus satu item beserta seluruh pengingatnya.
  Future<void> delete(String id) async {
    await _box.delete(id);
    await NotificationService.cancelItemReminders(id);
  }

  /// Hapus semua item milik sebuah grup (dipakai untuk cascade delete grup).
  /// Pengingat tiap item ikut dibatalkan agar tidak ada notifikasi yatim.
  Future<void> deleteByGroup(String groupId) async {
    final keys = _box.values
        .where((i) => i.groupId == groupId)
        .map((i) => i.id)
        .toList();
    await _box.deleteAll(keys);
    for (final id in keys) {
      await NotificationService.cancelItemReminders(id);
    }
  }

  /// sortOrder berikutnya untuk item baru di sebuah grup (ditaruh di akhir).
  int nextSortOrder(String groupId) {
    final items = getByGroup(groupId);
    if (items.isEmpty) return 0;
    return items.last.sortOrder + 1;
  }

  /// Stream item milik sebuah grup yang ikut berubah saat box di-update.
  Stream<List<Item>> watchByGroup(String groupId) async* {
    yield getByGroup(groupId);
    yield* _box.watch().map((_) => getByGroup(groupId));
  }
}
