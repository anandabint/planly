// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Planly';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get delete => 'Hapus';

  @override
  String get deleteAll => 'Hapus semua';

  @override
  String get close => 'Tutup';

  @override
  String get yes => 'Ya';

  @override
  String get undo => 'Urungkan';

  @override
  String get duplicate => 'Duplikat';

  @override
  String get unpaid => 'Belum bayar';

  @override
  String get paid => 'Sudah bayar';

  @override
  String get total => 'Total';

  @override
  String get urgent => 'Mendesak';

  @override
  String loadFailed(String error) {
    return 'Gagal memuat: $error';
  }

  @override
  String excelExportFailed(String error) {
    return 'Gagal export Excel: $error';
  }

  @override
  String get tabTasks => 'Tugas';

  @override
  String get tabFinance => 'Keuangan';

  @override
  String get tabGroups => 'Grup';

  @override
  String get tabSettings => 'Pengaturan';

  @override
  String get groupsEmpty => 'Belum ada grup.\nTekan + untuk membuat grup baru.';

  @override
  String urgentItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item',
    );
    return '$_temp0';
  }

  @override
  String unpaidColon(String amount) {
    return 'Belum bayar: $amount';
  }

  @override
  String get groupDuplicated => 'Grup diduplikat';

  @override
  String get deleteGroupTitle => 'Hapus grup?';

  @override
  String deleteGroupMessage(String title) {
    return 'Grup \"$title\" beserta semua item di dalamnya akan dihapus permanen.';
  }

  @override
  String get greetingMorning => 'Selamat pagi ☀️';

  @override
  String get greetingAfternoon => 'Selamat siang 🌤️';

  @override
  String get greetingEvening => 'Selamat sore 🌅';

  @override
  String get greetingNight => 'Selamat malam 🌙';

  @override
  String get groupNotFound => 'Grup tidak ditemukan.';

  @override
  String get exportGroupTooltip => 'Export grup';

  @override
  String get exportText => 'Export teks';

  @override
  String get exportExcel => 'Export Excel';

  @override
  String get editGroupTooltip => 'Edit grup';

  @override
  String exportShareSubject(String title) {
    return 'Export $title';
  }

  @override
  String itemDeleted(String name) {
    return '\"$name\" dihapus';
  }

  @override
  String get itemsEmpty => 'Belum ada item.\nTekan + untuk menambah item.';

  @override
  String get newGroup => 'Grup Baru';

  @override
  String get editGroup => 'Edit Grup';

  @override
  String get groupNameLabel => 'Nama grup';

  @override
  String get groupNameHint => 'mis. Belanja Bulanan';

  @override
  String get groupNameRequired => 'Nama grup wajib diisi';

  @override
  String get labelColor => 'Warna label';

  @override
  String get newItem => 'Item Baru';

  @override
  String get editItem => 'Edit Item';

  @override
  String get itemNameLabel => 'Nama item';

  @override
  String get itemNameHint => 'mis. Beras 5kg';

  @override
  String get itemNameRequired => 'Nama item wajib diisi';

  @override
  String get costLabel => 'Biaya (opsional)';

  @override
  String get costHelper => 'Kosongkan jika biaya belum diketahui';

  @override
  String get pickDueDateHelp => 'Pilih tanggal jatuh tempo';

  @override
  String get reminder => 'Pengingat';

  @override
  String get dueDateLabel => 'Tanggal jatuh tempo (opsional)';

  @override
  String get notSet => 'Tidak diatur';

  @override
  String get clearDateTooltip => 'Hapus tanggal';

  @override
  String get remindH7Title => 'Ingatkan H-7';

  @override
  String get remindH7Subtitle => '7 hari sebelum';

  @override
  String get remindH3Title => 'Ingatkan H-3';

  @override
  String get remindH3Subtitle => '3 hari sebelum';

  @override
  String get remindH1Title => 'Ingatkan H-1';

  @override
  String get remindH1Subtitle => 'Sehari sebelum';

  @override
  String get remindH0Title => 'Ingatkan hari H';

  @override
  String get remindH0Subtitle => 'Pada tanggal jatuh tempo';

  @override
  String get priority => 'Prioritas';

  @override
  String get priorityNone => 'Tidak mendesak';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityUrgent => 'Mendesak';

  @override
  String get paymentProofPhoto => 'Foto bukti bayar';

  @override
  String get addPhoto => 'Tambah Foto';

  @override
  String get removePhotoTooltip => 'Hapus foto';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galeri';

  @override
  String get financeTitle => 'Keuangan';

  @override
  String get summaryPerGroup => 'Ringkasan per grup';

  @override
  String get grandTotal => 'Total keseluruhan';

  @override
  String urgentItemsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item mendesak',
    );
    return '$_temp0';
  }

  @override
  String itemsPaidProgress(int paid, int total) {
    return '$paid/$total item lunas';
  }

  @override
  String unpaidAmount(String amount) {
    return 'Belum bayar $amount';
  }

  @override
  String get financeEmpty =>
      'Belum ada grup.\nBuat grup untuk melihat ringkasan keuangan.';

  @override
  String get tasksTitle => 'Tugas';

  @override
  String get filterAll => 'Semua';

  @override
  String get filterUrgent => 'Mendesak';

  @override
  String get filterDueSoon => 'Jatuh Tempo';

  @override
  String get filterUnpaid => 'Belum Bayar';

  @override
  String get tasksEmptyAll => 'Tidak ada tugas.\nSemua item sudah lunas 🎉';

  @override
  String get tasksEmptyUrgent => 'Tidak ada item mendesak.';

  @override
  String get tasksEmptyDueSoon => 'Tidak ada item dengan tenggat.';

  @override
  String get tasksEmptyUnpaid => 'Tidak ada item yang belum dibayar.';

  @override
  String get totalUnpaid => 'Total belum bayar';

  @override
  String itemMarkedPaid(String name) {
    return '\"$name\" ditandai lunas';
  }

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get sectionDisplay => 'Tampilan';

  @override
  String get darkMode => 'Mode gelap';

  @override
  String get language => 'Bahasa';

  @override
  String get sectionNotifications => 'Notifikasi';

  @override
  String get enableNotifications => 'Aktifkan notifikasi';

  @override
  String get reminderHour => 'Jam pengingat hari-H';

  @override
  String get sectionData => 'Data';

  @override
  String get exportAllExcel => 'Export semua grup ke Excel';

  @override
  String get deleteAllData => 'Hapus semua data';

  @override
  String get sectionAbout => 'Tentang';

  @override
  String get appNameLabel => 'Nama aplikasi';

  @override
  String get version => 'Versi';

  @override
  String get developer => 'Developer';

  @override
  String get license => 'Lisensi';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get sectionOther => 'Lainnya';

  @override
  String get reportBug => 'Laporkan bug';

  @override
  String get rateApp => 'Beri rating aplikasi';

  @override
  String get comingSoonPlayStore => 'Segera hadir di Play Store';

  @override
  String get noDataToExport => 'Belum ada data untuk diexport';

  @override
  String get exportAllShareText => 'Export semua grup Planly';

  @override
  String get deleteAllTitle => 'Hapus semua data?';

  @override
  String get deleteAllMessage => 'Yakin ingin menghapus semua grup dan item?';

  @override
  String get cannotBeUndoneTitle => 'Tidak bisa dibatalkan';

  @override
  String get deleteAllConfirmMessage =>
      'Semua data akan dihapus permanen dan tidak bisa dibatalkan. Lanjutkan?';

  @override
  String get allDataDeleted => 'Semua data telah dihapus';

  @override
  String cannotOpenUrl(String url) {
    return 'Tidak bisa membuka $url';
  }

  @override
  String get privacyPolicyBody =>
      'Planly dirancang dengan privasi sebagai prioritas utama.\n\n- Semua data tersimpan lokal di perangkat Anda\n- Tidak ada koneksi internet yang dibutuhkan\n- Tidak ada akun atau login yang diperlukan\n- Developer tidak memiliki akses ke data Anda\n- Tidak ada iklan atau pelacakan aktivitas\n- Izin kamera hanya digunakan untuk foto bukti bayar\n- Izin notifikasi hanya untuk pengingat jatuh tempo\n\nKode sumber aplikasi ini terbuka dan dapat diperiksa di github.com/anandabint/planly';
}
