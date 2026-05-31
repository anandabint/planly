import 'package:hive/hive.dart';

part 'item.g.dart';

/// Satu baris keperluan di dalam sebuah [Group].
@HiveType(typeId: 1)
class Item {
  /// UUID, dibuat saat item ditambahkan.
  @HiveField(0)
  final String id;

  /// FK ke [Group.id] pemilik item ini.
  @HiveField(1)
  final String groupId;

  /// Nama item. Wajib diisi.
  @HiveField(2)
  final String name;

  /// Biaya dalam rupiah tanpa desimal.
  /// Null artinya biaya belum diisi dan item ini TIDAK ikut perhitungan total.
  @HiveField(3)
  final int? cost;

  /// Status pembayaran. Default false (belum dibayar).
  @HiveField(4)
  final bool isPaid;

  /// Urutan tampil di dalam grup (manual, bukan alfabetis).
  @HiveField(5)
  final int sortOrder;

  const Item({
    required this.id,
    required this.groupId,
    required this.name,
    this.cost,
    this.isPaid = false,
    this.sortOrder = 0,
  });

  /// True jika item ini ikut diperhitungkan dalam total
  /// (punya biaya yang terisi).
  bool get countsTowardTotal => cost != null;

  /// Salin item dengan sebagian field diubah.
  ///
  /// Karena [cost] boleh null, set [clearCost] ke true untuk mengosongkan
  /// biaya. Mengisi [cost] sekaligus [clearCost] tidak diperbolehkan.
  Item copyWith({
    String? id,
    String? groupId,
    String? name,
    int? cost,
    bool clearCost = false,
    bool? isPaid,
    int? sortOrder,
  }) {
    assert(
      !(clearCost && cost != null),
      'Jangan set cost sekaligus clearCost.',
    );
    return Item(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      cost: clearCost ? null : (cost ?? this.cost),
      isPaid: isPaid ?? this.isPaid,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  String toString() =>
      'Item(id: $id, groupId: $groupId, name: $name, cost: $cost, '
      'isPaid: $isPaid, sortOrder: $sortOrder)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item &&
          other.id == id &&
          other.groupId == groupId &&
          other.name == name &&
          other.cost == cost &&
          other.isPaid == isPaid &&
          other.sortOrder == sortOrder;

  @override
  int get hashCode =>
      Object.hash(id, groupId, name, cost, isPaid, sortOrder);
}
