import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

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
  final _uuid = Uuid();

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

  /// Duplikat sebuah grup beserta seluruh itemnya.
  ///
  /// Grup baru memakai judul "judul-asli (Salinan)", ID baru, dan mewarisi
  /// warna label grup asal. Tiap item disalin dengan ID & groupId baru,
  /// [Item.isPaid] direset ke false, tenggat dan seluruh flag pengingat
  /// dikosongkan (dueDate null, remindH7/H3/H1/H0 false), serta foto bukti
  /// bayar dilepas (salinan yang belum dibayar belum punya bukti, sekaligus
  /// mencegah dua item berbagi satu file). Nama, biaya, dan sortOrder
  /// dipertahankan.
  ///
  /// Mengembalikan ID grup baru, atau null jika grup asal tidak ditemukan.
  Future<String?> duplicateGroup(String groupId) async {
    final original = getById(groupId);
    if (original == null) return null;

    final newGroup = Group(
      id: _uuid.v4(),
      title: '${original.title} (Salinan)',
      createdAt: DateTime.now(),
      color: original.color,
    );
    await add(newGroup);

    for (final item in _itemRepository.getByGroup(groupId)) {
      await _itemRepository.add(
        item.copyWith(
          id: _uuid.v4(),
          groupId: newGroup.id,
          isPaid: false,
          clearDueDate: true,
          remindH7: false,
          remindH3: false,
          remindH1: false,
          remindH0: false,
          clearPhoto: true,
        ),
      );
    }

    return newGroup.id;
  }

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
