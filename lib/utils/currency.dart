import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// Format biaya rupiah. Mengembalikan "–" (en dash) untuk biaya kosong (null),
/// bukan "Rp 0". Untuk nilai 0 yang nyata (mis. total) tetap "Rp 0".
String formatRupiah(int? cost) {
  if (cost == null) return '–';
  return _rupiah.format(cost);
}
