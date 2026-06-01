import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appName.
  ///
  /// In id, this message translates to:
  /// **'Planly'**
  String get appName;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get delete;

  /// No description provided for @deleteAll.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua'**
  String get deleteAll;

  /// No description provided for @close.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get close;

  /// No description provided for @yes.
  ///
  /// In id, this message translates to:
  /// **'Ya'**
  String get yes;

  /// No description provided for @undo.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get undo;

  /// No description provided for @duplicate.
  ///
  /// In id, this message translates to:
  /// **'Duplikat'**
  String get duplicate;

  /// No description provided for @unpaid.
  ///
  /// In id, this message translates to:
  /// **'Belum bayar'**
  String get unpaid;

  /// No description provided for @paid.
  ///
  /// In id, this message translates to:
  /// **'Sudah bayar'**
  String get paid;

  /// No description provided for @total.
  ///
  /// In id, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @urgent.
  ///
  /// In id, this message translates to:
  /// **'Mendesak'**
  String get urgent;

  /// No description provided for @loadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat: {error}'**
  String loadFailed(String error);

  /// No description provided for @excelExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal export Excel: {error}'**
  String excelExportFailed(String error);

  /// No description provided for @tabTasks.
  ///
  /// In id, this message translates to:
  /// **'Tugas'**
  String get tabTasks;

  /// No description provided for @tabFinance.
  ///
  /// In id, this message translates to:
  /// **'Keuangan'**
  String get tabFinance;

  /// No description provided for @tabGroups.
  ///
  /// In id, this message translates to:
  /// **'Grup'**
  String get tabGroups;

  /// No description provided for @tabSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get tabSettings;

  /// No description provided for @groupsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada grup.\nTekan + untuk membuat grup baru.'**
  String get groupsEmpty;

  /// No description provided for @urgentItemsCount.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} item}}'**
  String urgentItemsCount(int count);

  /// No description provided for @unpaidColon.
  ///
  /// In id, this message translates to:
  /// **'Belum bayar: {amount}'**
  String unpaidColon(String amount);

  /// No description provided for @groupDuplicated.
  ///
  /// In id, this message translates to:
  /// **'Grup diduplikat'**
  String get groupDuplicated;

  /// No description provided for @deleteGroupTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus grup?'**
  String get deleteGroupTitle;

  /// No description provided for @deleteGroupMessage.
  ///
  /// In id, this message translates to:
  /// **'Grup \"{title}\" beserta semua item di dalamnya akan dihapus permanen.'**
  String deleteGroupMessage(String title);

  /// No description provided for @greetingMorning.
  ///
  /// In id, this message translates to:
  /// **'Selamat pagi ☀️'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In id, this message translates to:
  /// **'Selamat siang 🌤️'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In id, this message translates to:
  /// **'Selamat sore 🌅'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In id, this message translates to:
  /// **'Selamat malam 🌙'**
  String get greetingNight;

  /// No description provided for @groupNotFound.
  ///
  /// In id, this message translates to:
  /// **'Grup tidak ditemukan.'**
  String get groupNotFound;

  /// No description provided for @exportGroupTooltip.
  ///
  /// In id, this message translates to:
  /// **'Export grup'**
  String get exportGroupTooltip;

  /// No description provided for @exportText.
  ///
  /// In id, this message translates to:
  /// **'Export teks'**
  String get exportText;

  /// No description provided for @exportExcel.
  ///
  /// In id, this message translates to:
  /// **'Export Excel'**
  String get exportExcel;

  /// No description provided for @editGroupTooltip.
  ///
  /// In id, this message translates to:
  /// **'Edit grup'**
  String get editGroupTooltip;

  /// No description provided for @exportShareSubject.
  ///
  /// In id, this message translates to:
  /// **'Export {title}'**
  String exportShareSubject(String title);

  /// No description provided for @itemDeleted.
  ///
  /// In id, this message translates to:
  /// **'\"{name}\" dihapus'**
  String itemDeleted(String name);

  /// No description provided for @itemsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada item.\nTekan + untuk menambah item.'**
  String get itemsEmpty;

  /// No description provided for @newGroup.
  ///
  /// In id, this message translates to:
  /// **'Grup Baru'**
  String get newGroup;

  /// No description provided for @editGroup.
  ///
  /// In id, this message translates to:
  /// **'Edit Grup'**
  String get editGroup;

  /// No description provided for @groupNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama grup'**
  String get groupNameLabel;

  /// No description provided for @groupNameHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Belanja Bulanan'**
  String get groupNameHint;

  /// No description provided for @groupNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama grup wajib diisi'**
  String get groupNameRequired;

  /// No description provided for @labelColor.
  ///
  /// In id, this message translates to:
  /// **'Warna label'**
  String get labelColor;

  /// No description provided for @newItem.
  ///
  /// In id, this message translates to:
  /// **'Item Baru'**
  String get newItem;

  /// No description provided for @editItem.
  ///
  /// In id, this message translates to:
  /// **'Edit Item'**
  String get editItem;

  /// No description provided for @itemNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama item'**
  String get itemNameLabel;

  /// No description provided for @itemNameHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Beras 5kg'**
  String get itemNameHint;

  /// No description provided for @itemNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama item wajib diisi'**
  String get itemNameRequired;

  /// No description provided for @costLabel.
  ///
  /// In id, this message translates to:
  /// **'Biaya (opsional)'**
  String get costLabel;

  /// No description provided for @costHelper.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan jika biaya belum diketahui'**
  String get costHelper;

  /// No description provided for @pickDueDateHelp.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal jatuh tempo'**
  String get pickDueDateHelp;

  /// No description provided for @reminder.
  ///
  /// In id, this message translates to:
  /// **'Pengingat'**
  String get reminder;

  /// No description provided for @dueDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal jatuh tempo (opsional)'**
  String get dueDateLabel;

  /// No description provided for @notSet.
  ///
  /// In id, this message translates to:
  /// **'Tidak diatur'**
  String get notSet;

  /// No description provided for @clearDateTooltip.
  ///
  /// In id, this message translates to:
  /// **'Hapus tanggal'**
  String get clearDateTooltip;

  /// No description provided for @remindH7Title.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan H-7'**
  String get remindH7Title;

  /// No description provided for @remindH7Subtitle.
  ///
  /// In id, this message translates to:
  /// **'7 hari sebelum'**
  String get remindH7Subtitle;

  /// No description provided for @remindH3Title.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan H-3'**
  String get remindH3Title;

  /// No description provided for @remindH3Subtitle.
  ///
  /// In id, this message translates to:
  /// **'3 hari sebelum'**
  String get remindH3Subtitle;

  /// No description provided for @remindH1Title.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan H-1'**
  String get remindH1Title;

  /// No description provided for @remindH1Subtitle.
  ///
  /// In id, this message translates to:
  /// **'Sehari sebelum'**
  String get remindH1Subtitle;

  /// No description provided for @remindH0Title.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan hari H'**
  String get remindH0Title;

  /// No description provided for @remindH0Subtitle.
  ///
  /// In id, this message translates to:
  /// **'Pada tanggal jatuh tempo'**
  String get remindH0Subtitle;

  /// No description provided for @priority.
  ///
  /// In id, this message translates to:
  /// **'Prioritas'**
  String get priority;

  /// No description provided for @priorityNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak mendesak'**
  String get priorityNone;

  /// No description provided for @priorityNormal.
  ///
  /// In id, this message translates to:
  /// **'Normal'**
  String get priorityNormal;

  /// No description provided for @priorityUrgent.
  ///
  /// In id, this message translates to:
  /// **'Mendesak'**
  String get priorityUrgent;

  /// No description provided for @paymentProofPhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto bukti bayar'**
  String get paymentProofPhoto;

  /// No description provided for @addPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tambah Foto'**
  String get addPhoto;

  /// No description provided for @removePhotoTooltip.
  ///
  /// In id, this message translates to:
  /// **'Hapus foto'**
  String get removePhotoTooltip;

  /// No description provided for @camera.
  ///
  /// In id, this message translates to:
  /// **'Kamera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In id, this message translates to:
  /// **'Galeri'**
  String get gallery;

  /// No description provided for @financeTitle.
  ///
  /// In id, this message translates to:
  /// **'Keuangan'**
  String get financeTitle;

  /// No description provided for @summaryPerGroup.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan per grup'**
  String get summaryPerGroup;

  /// No description provided for @grandTotal.
  ///
  /// In id, this message translates to:
  /// **'Total keseluruhan'**
  String get grandTotal;

  /// No description provided for @urgentItemsLabel.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} item mendesak}}'**
  String urgentItemsLabel(int count);

  /// No description provided for @itemsPaidProgress.
  ///
  /// In id, this message translates to:
  /// **'{paid}/{total} item lunas'**
  String itemsPaidProgress(int paid, int total);

  /// No description provided for @unpaidAmount.
  ///
  /// In id, this message translates to:
  /// **'Belum bayar {amount}'**
  String unpaidAmount(String amount);

  /// No description provided for @financeEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada grup.\nBuat grup untuk melihat ringkasan keuangan.'**
  String get financeEmpty;

  /// No description provided for @tasksTitle.
  ///
  /// In id, this message translates to:
  /// **'Tugas'**
  String get tasksTitle;

  /// No description provided for @filterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get filterAll;

  /// No description provided for @filterUrgent.
  ///
  /// In id, this message translates to:
  /// **'Mendesak'**
  String get filterUrgent;

  /// No description provided for @filterDueSoon.
  ///
  /// In id, this message translates to:
  /// **'Jatuh Tempo'**
  String get filterDueSoon;

  /// No description provided for @filterUnpaid.
  ///
  /// In id, this message translates to:
  /// **'Belum Bayar'**
  String get filterUnpaid;

  /// No description provided for @tasksEmptyAll.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tugas.\nSemua item sudah lunas 🎉'**
  String get tasksEmptyAll;

  /// No description provided for @tasksEmptyUrgent.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada item mendesak.'**
  String get tasksEmptyUrgent;

  /// No description provided for @tasksEmptyDueSoon.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada item dengan tenggat.'**
  String get tasksEmptyDueSoon;

  /// No description provided for @tasksEmptyUnpaid.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada item yang belum dibayar.'**
  String get tasksEmptyUnpaid;

  /// No description provided for @totalUnpaid.
  ///
  /// In id, this message translates to:
  /// **'Total belum bayar'**
  String get totalUnpaid;

  /// No description provided for @itemMarkedPaid.
  ///
  /// In id, this message translates to:
  /// **'\"{name}\" ditandai lunas'**
  String itemMarkedPaid(String name);

  /// No description provided for @settingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsTitle;

  /// No description provided for @sectionDisplay.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get sectionDisplay;

  /// No description provided for @darkMode.
  ///
  /// In id, this message translates to:
  /// **'Mode gelap'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @sectionNotifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get sectionNotifications;

  /// No description provided for @enableNotifications.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan notifikasi'**
  String get enableNotifications;

  /// No description provided for @reminderHour.
  ///
  /// In id, this message translates to:
  /// **'Jam pengingat hari-H'**
  String get reminderHour;

  /// No description provided for @sectionData.
  ///
  /// In id, this message translates to:
  /// **'Data'**
  String get sectionData;

  /// No description provided for @exportAllExcel.
  ///
  /// In id, this message translates to:
  /// **'Export semua grup ke Excel'**
  String get exportAllExcel;

  /// No description provided for @deleteAllData.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua data'**
  String get deleteAllData;

  /// No description provided for @sectionAbout.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get sectionAbout;

  /// No description provided for @appNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama aplikasi'**
  String get appNameLabel;

  /// No description provided for @version.
  ///
  /// In id, this message translates to:
  /// **'Versi'**
  String get version;

  /// No description provided for @developer.
  ///
  /// In id, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @license.
  ///
  /// In id, this message translates to:
  /// **'Lisensi'**
  String get license;

  /// No description provided for @privacyPolicy.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan privasi'**
  String get privacyPolicy;

  /// No description provided for @sectionOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get sectionOther;

  /// No description provided for @reportBug.
  ///
  /// In id, this message translates to:
  /// **'Laporkan bug'**
  String get reportBug;

  /// No description provided for @rateApp.
  ///
  /// In id, this message translates to:
  /// **'Beri rating aplikasi'**
  String get rateApp;

  /// No description provided for @comingSoonPlayStore.
  ///
  /// In id, this message translates to:
  /// **'Segera hadir di Play Store'**
  String get comingSoonPlayStore;

  /// No description provided for @noDataToExport.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data untuk diexport'**
  String get noDataToExport;

  /// No description provided for @exportAllShareText.
  ///
  /// In id, this message translates to:
  /// **'Export semua grup Planly'**
  String get exportAllShareText;

  /// No description provided for @deleteAllTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua data?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllMessage.
  ///
  /// In id, this message translates to:
  /// **'Yakin ingin menghapus semua grup dan item?'**
  String get deleteAllMessage;

  /// No description provided for @cannotBeUndoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa dibatalkan'**
  String get cannotBeUndoneTitle;

  /// No description provided for @deleteAllConfirmMessage.
  ///
  /// In id, this message translates to:
  /// **'Semua data akan dihapus permanen dan tidak bisa dibatalkan. Lanjutkan?'**
  String get deleteAllConfirmMessage;

  /// No description provided for @allDataDeleted.
  ///
  /// In id, this message translates to:
  /// **'Semua data telah dihapus'**
  String get allDataDeleted;

  /// No description provided for @cannotOpenUrl.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa membuka {url}'**
  String cannotOpenUrl(String url);

  /// No description provided for @privacyPolicyBody.
  ///
  /// In id, this message translates to:
  /// **'Planly dirancang dengan privasi sebagai prioritas utama.\n\n- Semua data tersimpan lokal di perangkat Anda\n- Tidak ada koneksi internet yang dibutuhkan\n- Tidak ada akun atau login yang diperlukan\n- Developer tidak memiliki akses ke data Anda\n- Tidak ada iklan atau pelacakan aktivitas\n- Izin kamera hanya digunakan untuk foto bukti bayar\n- Izin notifikasi hanya untuk pengingat jatuh tempo\n\nKode sumber aplikasi ini terbuka dan dapat diperiksa di github.com/anandabint/planly'**
  String get privacyPolicyBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
