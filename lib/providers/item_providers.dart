import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/item.dart';
import 'repository_providers.dart';

/// Stream daftar item milik sebuah grup, terurut sesuai [Item.sortOrder].
/// Otomatis ikut berubah saat box item di-update.
final itemsStreamProvider =
    StreamProvider.family<List<Item>, String>((ref, groupId) {
  return ref.watch(itemRepositoryProvider).watchByGroup(groupId);
});
