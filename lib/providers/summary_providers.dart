import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'group_providers.dart';

/// Total "belum bayar" dari SELURUH grup (jumlah unpaid tiap grup).
///
/// Disusun dari [groupsStreamProvider] + [groupTotalsProvider] per grup,
/// sehingga ikut reaktif saat grup atau item mana pun berubah. 0 saat data
/// belum termuat.
final totalUnpaidAllGroupsProvider = Provider<int>((ref) {
  return ref.watch(groupsStreamProvider).maybeWhen(
        data: (groups) {
          var total = 0;
          for (final group in groups) {
            total += ref.watch(groupTotalsProvider(group.id)).unpaid;
          }
          return total;
        },
        orElse: () => 0,
      );
});

/// Jumlah item mendesak ([Item.isUrgent]) dari SELURUH grup. Lihat catatan
/// reaktivitas pada [totalUnpaidAllGroupsProvider]. 0 saat data belum termuat.
final urgentItemCountAllGroupsProvider = Provider<int>((ref) {
  return ref.watch(groupsStreamProvider).maybeWhen(
        data: (groups) {
          var count = 0;
          for (final group in groups) {
            count += ref.watch(urgentItemCountProvider(group.id));
          }
          return count;
        },
        orElse: () => 0,
      );
});
