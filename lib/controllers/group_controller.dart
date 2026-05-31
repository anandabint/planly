import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/group.dart';
import '../providers/repository_providers.dart';
import '../repositories/group_repository.dart';

final _uuid = Uuid();

/// Aksi tambah/edit/hapus grup. State-nya `void` karena daftar grup yang
/// reaktif diekspos lewat `groupsStreamProvider`.
class GroupController extends Notifier<void> {
  @override
  void build() {}

  GroupRepository get _repo => ref.read(groupRepositoryProvider);

  /// Tambah grup baru. [color] null berarti grup tanpa warna.
  /// Mengembalikan grup yang dibuat.
  Future<Group> add(String title, {int? color}) async {
    final group = Group(
      id: _uuid.v4(),
      title: title.trim(),
      createdAt: DateTime.now(),
      color: color,
    );
    await _repo.add(group);
    return group;
  }

  /// Perbarui nama dan warna grup sekaligus. [color] null menghapus warna.
  /// Tidak melakukan apa-apa jika grup tidak ditemukan.
  Future<void> edit(String id, {required String title, int? color}) async {
    final existing = _repo.getById(id);
    if (existing == null) return;
    // Bangun ulang langsung (bukan copyWith) agar warna bisa dikosongkan.
    await _repo.update(
      Group(
        id: existing.id,
        title: title.trim(),
        createdAt: existing.createdAt,
        color: color,
      ),
    );
  }

  /// Duplikat grup beserta itemnya (item disalin dengan status belum bayar).
  /// Mengembalikan ID grup baru, atau null jika grup asal tidak ditemukan.
  Future<String?> duplicate(String groupId) => _repo.duplicateGroup(groupId);

  /// Hapus grup beserta seluruh item di dalamnya (cascade di repository).
  Future<void> delete(String id) => _repo.delete(id);
}

final groupControllerProvider =
    NotifierProvider<GroupController, void>(GroupController.new);
