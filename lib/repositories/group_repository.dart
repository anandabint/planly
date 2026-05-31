import 'package:hive/hive.dart';

import '../models/group.dart';
import 'item_repository.dart';

/// Akses CRUD untuk [Group] di Hive. Disimpan dengan key = [Group.id].
///
/// Menghapus grup juga menghapus seluruh item di dalamnya (cascade) lewat
/// [ItemRepository].
class GroupRepository {
  GroupRepository(this._box, this._itemRepository);

  final Box<Group> _box;
  final ItemRepository _itemRepository;

  /// Semua grup, terurut dari yang terbaru.
  List<Group> getAll() {
    final groups = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return groups;
  }

  /// Ambil satu grup berdasarkan id, atau null jika tidak ada.
  Group? getById(String id) => _box.get(id);

  /// Tambah grup baru.
  Future<void> add(Group group) => _box.put(group.id, group);

  /// Perbarui grup yang sudah ada (key sama = ditimpa).
  Future<void> update(Group group) => _box.put(group.id, group);

  /// Hapus grup beserta semua item di dalamnya (cascade delete).
  Future<void> delete(String id) async {
    await _itemRepository.deleteByGroup(id);
    await _box.delete(id);
  }

  /// Stream daftar grup yang ikut berubah saat box di-update.
  Stream<List<Group>> watchAll() async* {
    yield getAll();
    yield* _box.watch().map((_) => getAll());
  }
}
