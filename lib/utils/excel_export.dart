import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

import '../models/group.dart';
import '../models/group_totals.dart';
import '../models/item.dart';
import 'currency.dart';

/// Buat file `.xlsx` untuk satu grup dan simpan ke app directory.
///
/// Berisi satu sheet (dinamai judul grup) dengan kolom:
/// No | Item | Biaya | Status | Prioritas | Jatuh Tempo, lalu baris footer
/// total belum bayar / lunas / keseluruhan. Mengembalikan path file.
Future<String> exportGroupToExcel(Group group, List<Item> items) async {
  final excel = Excel.createExcel();

  // Sheet bawaan bernama 'Sheet1' diganti namanya menjadi judul grup
  // (disanitasi agar memenuhi batasan nama sheet Excel).
  final sheetName = _safeSheetName(group.title);
  final defaultSheet = excel.getDefaultSheet() ?? excel.tables.keys.first;
  if (defaultSheet != sheetName) {
    excel.rename(defaultSheet, sheetName);
  }
  _writeGroupSheet(excel[sheetName], items);

  return _saveWorkbook(excel, _safeFileName(group.title));
}

/// Buat satu file `.xlsx` berisi SEMUA grup, satu sheet per grup.
///
/// [entries] adalah pasangan grup beserta itemnya. Mengembalikan path file.
Future<String> exportAllGroupsToExcel(
  List<({Group group, List<Item> items})> entries,
) async {
  final excel = Excel.createExcel();
  final defaultSheet = excel.getDefaultSheet() ?? excel.tables.keys.first;

  final usedNames = <String>{};
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i];
    final name = _uniqueSheetName(entry.group.title, usedNames);
    // Grup pertama mewarisi sheet bawaan lewat rename; grup berikutnya memakai
    // sheet baru. Sengaja TIDAK memakai excel.delete() pada sheet default:
    // operasi itu menyisakan sheet kosong sebagai sheet pertama/aktif sehingga
    // file hasil tampak kosong saat dibuka — itulah akar bug "Export Semua
    // Grup". Pola rename ini sama dengan exportGroupToExcel yang sudah jalan.
    if (i == 0 && name != defaultSheet) {
      excel.rename(defaultSheet, name);
    }
    _writeGroupSheet(excel[name], entry.items);
  }

  return _saveWorkbook(excel, 'Planly - Semua Grup');
}

/// Tulis header, baris data (urut sortOrder), dan footer total ke [sheet].
void _writeGroupSheet(Sheet sheet, List<Item> items) {
  sheet.appendRow([
    TextCellValue('No'),
    TextCellValue('Item'),
    TextCellValue('Biaya'),
    TextCellValue('Status'),
    TextCellValue('Prioritas'),
    TextCellValue('Jatuh Tempo'),
  ]);

  final sorted = [...items]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  for (var i = 0; i < sorted.length; i++) {
    final item = sorted[i];
    sheet.appendRow([
      IntCellValue(i + 1),
      TextCellValue(item.name),
      item.cost != null
          ? TextCellValue(formatRupiah(item.cost))
          : TextCellValue('-'),
      TextCellValue(item.isPaid ? 'Lunas' : 'Belum'),
      TextCellValue(_priorityLabel(item.priority)),
      TextCellValue(item.dueDate != null ? _formatDate(item.dueDate!) : '-'),
    ]);
  }

  final totals = GroupTotals.fromItems(sorted);
  sheet.appendRow([TextCellValue('')]); // pemisah
  _appendTotal(sheet, 'Total belum bayar', totals.unpaid);
  _appendTotal(sheet, 'Total lunas', totals.paid);
  _appendTotal(sheet, 'Total keseluruhan', totals.total);

  _styleSheet(sheet, dataCount: sorted.length);
}

/// Encode workbook dan simpan ke `<app docs>/exports/<baseName>.xlsx`.
Future<String> _saveWorkbook(Excel excel, String baseName) async {
  final bytes = excel.encode();
  if (bytes == null) {
    throw StateError('Gagal meng-encode file Excel.');
  }

  final dir = await getApplicationDocumentsDirectory();
  final exportsDir = Directory('${dir.path}${Platform.pathSeparator}exports');
  if (!await exportsDir.exists()) {
    await exportsDir.create(recursive: true);
  }
  final path =
      '${exportsDir.path}${Platform.pathSeparator}$baseName.xlsx';
  await File(path).writeAsBytes(bytes);
  return path;
}

/// Tambah satu baris total: kosong | label | nominal (format "Rp 8.500").
void _appendTotal(Sheet sheet, String label, int amount) {
  sheet.appendRow([
    TextCellValue(''),
    TextCellValue(label),
    TextCellValue(formatRupiah(amount)),
  ]);
}

/// Tebalkan header & footer, dan setel lebar kolom agar mudah dibaca.
void _styleSheet(Sheet sheet, {required int dataCount}) {
  final headerStyle = CellStyle(bold: true);
  for (var c = 0; c < 6; c++) {
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0))
        .cellStyle = headerStyle;
  }
  // header(1) + data + baris kosong pemisah → footer mulai di sini.
  final footerStart = dataCount + 2;
  for (var r = footerStart; r < footerStart + 3; r++) {
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r))
        .cellStyle = CellStyle(bold: true);
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: r))
        .cellStyle = CellStyle(bold: true);
  }

  sheet.setColumnWidth(0, 6);
  sheet.setColumnWidth(1, 28);
  sheet.setColumnWidth(2, 16);
  sheet.setColumnWidth(3, 10);
  sheet.setColumnWidth(4, 12);
  sheet.setColumnWidth(5, 16);
}

String _priorityLabel(int priority) {
  switch (priority) {
    case 2:
      return 'Mendesak';
    case 1:
      return 'Normal';
    default:
      return '-';
  }
}

/// Singkatan bulan Bahasa Indonesia (konsisten dengan format tanggal app).
const _monthAbbr = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Format tanggal "dd MMM yyyy", mis. "01 Jun 2026".
String _formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_monthAbbr[d.month - 1]} ${d.year}';

/// Nama sheet yang valid: tanpa karakter terlarang `[ ] : * ? / \`,
/// tidak kosong, dan maksimal 31 karakter.
String _safeSheetName(String title) {
  var name = title.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
  if (name.isEmpty) name = 'Sheet1';
  if (name.length > 31) name = name.substring(0, 31).trim();
  return name;
}

/// Nama sheet unik (Excel melarang nama sheet ganda). Menambah akhiran
/// " (2)", " (3)", ... bila bentrok, dan mendaftarkannya ke [used].
String _uniqueSheetName(String title, Set<String> used) {
  final base = _safeSheetName(title);
  var name = base;
  var i = 2;
  while (used.contains(name)) {
    final suffix = ' ($i)';
    final maxBase = 31 - suffix.length;
    final trimmed = base.length > maxBase ? base.substring(0, maxBase) : base;
    name = '$trimmed$suffix';
    i++;
  }
  used.add(name);
  return name;
}

/// Nama file aman: ganti karakter non-alfanumerik dengan `_`.
String _safeFileName(String title) {
  final name = title.replaceAll(RegExp(r'[^A-Za-z0-9 _-]'), '_').trim();
  return name.isEmpty ? 'grup' : name;
}
