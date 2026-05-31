import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/group_repository.dart';
import '../repositories/item_repository.dart';
import 'box_providers.dart';

/// Repository item, dibangun dari box item.
final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  return ItemRepository(ref.watch(itemsBoxProvider));
});

/// Repository grup. Bergantung pada [itemRepositoryProvider] untuk cascade
/// delete item saat grup dihapus.
final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return GroupRepository(
    ref.watch(groupsBoxProvider),
    ref.watch(itemRepositoryProvider),
  );
});
