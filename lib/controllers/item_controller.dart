import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/item.dart';
import '../providers/repository_providers.dart';
import '../repositories/item_repository.dart';
import '../services/notification_service.dart';

final _uuid = Uuid();

/// Aksi tambah/edit/hapus item dan toggle status bayar. State-nya `void`
/// karena daftar item yang reaktif diekspos lewat `itemsStreamProvider`.
class ItemController extends Notifier<void> {
  @override
  void build() {}

  ItemRepository get _repo => ref.read(itemRepositoryProvider);

  /// Tambah item baru ke sebuah grup. [cost] boleh null (biaya kosong).
  /// sortOrder ditentukan otomatis (ditaruh di akhir grup).
  Future<Item> add({
    required String groupId,
    required String name,
    int? cost,
    DateTime? dueDate,
    bool remindH7 = false,
    bool remindH3 = false,
    bool remindH1 = false,
    bool remindH0 = false,
    String? photoPath,
    int priority = 0,
  }) async {
    final item = Item(
      id: _uuid.v4(),
      groupId: groupId,
      name: name.trim(),
      cost: cost,
      sortOrder: _repo.nextSortOrder(groupId),
      dueDate: dueDate,
      remindH7: remindH7,
      remindH3: remindH3,
      remindH1: remindH1,
      remindH0: remindH0,
      photoPath: photoPath,
      priority: priority,
    );
    await _repo.add(item);
    return item;
  }

  /// Edit item. Field yang null dibiarkan apa adanya. Untuk mengosongkan
  /// biaya/tenggat, set [clearCost]/[clearDueDate] ke true (bukan dengan
  /// mengirim nilai null).
  Future<void> edit({
    required String id,
    String? name,
    int? cost,
    bool clearCost = false,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? remindH7,
    bool? remindH3,
    bool? remindH1,
    bool? remindH0,
    String? photoPath,
    bool clearPhoto = false,
    int? priority,
  }) async {
    final existing = _repo.getById(id);
    if (existing == null) return;
    await _repo.update(
      existing.copyWith(
        name: name?.trim(),
        cost: cost,
        clearCost: clearCost,
        dueDate: dueDate,
        clearDueDate: clearDueDate,
        remindH7: remindH7,
        remindH3: remindH3,
        remindH1: remindH1,
        remindH0: remindH0,
        photoPath: photoPath,
        clearPhoto: clearPhoto,
        priority: priority,
      ),
    );
  }

  /// Balik status bayar item (belum <-> sudah).
  Future<void> togglePaid(String id) async {
    final existing = _repo.getById(id);
    if (existing == null) return;
    await _repo.update(existing.copyWith(isPaid: !existing.isPaid));
  }

  /// Set status bayar item secara eksplisit (dipakai checkbox). Saat item
  /// ditandai lunas, semua pengingatnya dibatalkan.
  Future<void> setPaid(String id, bool isPaid) async {
    final existing = _repo.getById(id);
    if (existing == null || existing.isPaid == isPaid) return;
    await _repo.update(existing.copyWith(isPaid: isPaid));
    if (isPaid) {
      await NotificationService.cancelItemReminders(id);
    }
  }

  /// Hapus item.
  Future<void> delete(String id) => _repo.delete(id);

  /// Kembalikan item yang baru saja dihapus (untuk fitur undo). Disimpan ulang
  /// apa adanya sehingga id dan sortOrder tetap sama.
  Future<void> restore(Item item) => _repo.add(item);
}

final itemControllerProvider =
    NotifierProvider<ItemController, void>(ItemController.new);
