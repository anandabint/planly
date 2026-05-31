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

  /// Tambah grup baru. Mengembalikan grup yang dibuat.
  Future<Group> add(String title) async {
    final group = Group(
      id: _uuid.v4(),
      title: title.trim(),
      createdAt: DateTime.now(),
    );
    await _repo.add(group);
    return group;
  }

  /// Ganti nama grup. Tidak melakukan apa-apa jika grup tidak ditemukan.
  Future<void> rename(String id, String title) async {
    final existing = _repo.getById(id);
    if (existing == null) return;
    await _repo.update(existing.copyWith(title: title.trim()));
  }

  /// Hapus grup beserta seluruh item di dalamnya (cascade di repository).
  Future<void> delete(String id) => _repo.delete(id);
}

final groupControllerProvider =
    NotifierProvider<GroupController, void>(GroupController.new);
