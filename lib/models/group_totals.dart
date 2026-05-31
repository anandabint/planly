import 'item.dart';

/// Ringkasan biaya sebuah grup. Nilai turunan (derived), TIDAK disimpan di Hive.
///
/// Aturan bisnis:
/// - Item dengan [Item.cost] null tidak ikut perhitungan.
/// - [unpaid] = total biaya item yang belum dibayar.
/// - [paid] = total biaya item yang sudah dibayar.
class GroupTotals {
  const GroupTotals({this.unpaid = 0, this.paid = 0});

  /// Total biaya item yang belum dibayar (cost terisi & isPaid == false).
  final int unpaid;

  /// Total biaya item yang sudah dibayar (cost terisi & isPaid == true).
  final int paid;

  /// Total seluruh biaya yang ikut perhitungan.
  int get total => unpaid + paid;

  static const empty = GroupTotals();

  /// Hitung total dari sekumpulan item.
  factory GroupTotals.fromItems(Iterable<Item> items) {
    var unpaid = 0;
    var paid = 0;
    for (final item in items) {
      final cost = item.cost;
      if (cost == null) continue; // tanpa biaya -> tidak dihitung
      if (item.isPaid) {
        paid += cost;
      } else {
        unpaid += cost;
      }
    }
    return GroupTotals(unpaid: unpaid, paid: paid);
  }

  @override
  String toString() => 'GroupTotals(unpaid: $unpaid, paid: $paid, total: $total)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GroupTotals && other.unpaid == unpaid && other.paid == paid;

  @override
  int get hashCode => Object.hash(unpaid, paid);
}
