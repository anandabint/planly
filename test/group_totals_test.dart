import 'package:flutter_test/flutter_test.dart';
import 'package:keperluan/models/group_totals.dart';
import 'package:keperluan/models/item.dart';

Item _item({int? cost, bool isPaid = false}) => Item(
      id: 'x',
      groupId: 'g',
      name: 'n',
      cost: cost,
      isPaid: isPaid,
    );

void main() {
  group('GroupTotals.fromItems', () {
    test('list kosong -> semua nol', () {
      final t = GroupTotals.fromItems(const []);
      expect(t.unpaid, 0);
      expect(t.paid, 0);
      expect(t.total, 0);
    });

    test('item tanpa biaya (cost null) tidak ikut dihitung', () {
      final t = GroupTotals.fromItems([
        _item(cost: null, isPaid: false),
        _item(cost: null, isPaid: true),
        _item(cost: 10000, isPaid: false),
      ]);
      expect(t.unpaid, 10000);
      expect(t.paid, 0);
      expect(t.total, 10000);
    });

    test('pisah belum bayar vs sudah bayar', () {
      final t = GroupTotals.fromItems([
        _item(cost: 10000, isPaid: false),
        _item(cost: 5000, isPaid: false),
        _item(cost: 25000, isPaid: true),
      ]);
      expect(t.unpaid, 15000);
      expect(t.paid, 25000);
      expect(t.total, 40000);
    });

    test('value equality', () {
      expect(
        const GroupTotals(unpaid: 1, paid: 2),
        const GroupTotals(unpaid: 1, paid: 2),
      );
    });
  });
}
