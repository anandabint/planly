import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/group.dart';
import '../models/group_totals.dart';
import 'item_providers.dart';
import 'repository_providers.dart';

/// Stream daftar semua grup (terbaru dulu), reaktif terhadap perubahan box.
final groupsStreamProvider = StreamProvider<List<Group>>((ref) {
  return ref.watch(groupRepositoryProvider).watchAll();
});

/// Satu grup berdasarkan id (untuk header layar detail), atau null jika
/// grup sudah dihapus.
final groupByIdProvider = Provider.family<Group?, String>((ref, id) {
  return ref.watch(groupsStreamProvider).maybeWhen(
        data: (groups) {
          for (final g in groups) {
            if (g.id == id) return g;
          }
          return null;
        },
        orElse: () => null,
      );
});

/// Perhitungan total (belum bayar / sudah bayar / total) untuk sebuah grup.
///
/// Logika perhitungan tinggal di provider layer ini, BUKAN di UI. Saat item
/// belum termuat, kembalikan [GroupTotals.empty].
final groupTotalsProvider = Provider.family<GroupTotals, String>((ref, groupId) {
  return ref.watch(itemsStreamProvider(groupId)).maybeWhen(
        data: GroupTotals.fromItems,
        orElse: () => GroupTotals.empty,
      );
});

/// Jumlah item "mendesak" dalam sebuah grup (lihat [Item.isUrgent]): prioritas
/// mendesak atau tenggat tinggal <= 3 hari yang belum lunas. Dipakai untuk
/// badge merah di daftar grup. 0 saat item belum termuat.
final urgentItemCountProvider = Provider.family<int, String>((ref, groupId) {
  return ref.watch(itemsStreamProvider(groupId)).maybeWhen(
        data: (items) => items.where((i) => i.isUrgent).length,
        orElse: () => 0,
      );
});
