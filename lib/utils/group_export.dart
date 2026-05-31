import '../models/group.dart';
import '../models/item.dart';
import 'currency.dart';

String buildExportText(Group group, List<Item> items) {
  final buffer = StringBuffer();

  buffer.writeln(group.title);
  buffer.writeln();

  for (final item in items) {
    final check = item.isPaid ? '✓' : '□';
    final cost = item.cost != null ? formatRupiah(item.cost) : '–';
    buffer.writeln('$check ${item.name.padRight(20)} $cost');
  }

  buffer.writeln();
  buffer.writeln('─' * 34);

  int belumBayar = 0;
  int sudahBayar = 0;
  for (final item in items) {
    if (item.cost == null) continue;
    if (item.isPaid) {
      sudahBayar += item.cost!;
    } else {
      belumBayar += item.cost!;
    }
  }
  final total = belumBayar + sudahBayar;

  buffer.writeln('Belum bayar : ${formatRupiah(belumBayar)}');
  buffer.writeln('Sudah bayar : ${formatRupiah(sudahBayar)}');
  buffer.writeln('Total       : ${formatRupiah(total)}');

  return buffer.toString();
}