import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/item.dart';

/// Layanan notifikasi lokal untuk pengingat tenggat ([Item.dueDate]).
///
/// Semua anggota statis karena hanya butuh satu instance plugin untuk seluruh
/// aplikasi. Panggil [init] sekali di `main` sebelum menjadwalkan apa pun.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Channel Android untuk semua pengingat keperluan.
  static const String _channelId = 'item_reminders';
  static const String _channelName = 'Pengingat Keperluan';
  static const String _channelDescription =
      'Notifikasi pengingat tenggat item keperluan.';

  /// Offset ID notifikasi per jenis pengingat. ID final =
  /// `item.id.hashCode + offset`, sehingga tiap item punya 4 slot unik dan
  /// bisa dibatalkan satu per satu.
  static const int _offsetH7 = 0;
  static const int _offsetH3 = 1;
  static const int _offsetH1 = 2;
  static const int _offsetH0 = 3;

  static bool _initialized = false;

  /// Inisialisasi plugin + database timezone, lalu minta izin notifikasi
  /// (Android 13+). Idempoten: pemanggilan kedua tidak melakukan apa-apa.
  static Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    // Lokasi lokal dibiarkan default (UTC); penjadwalan tetap akurat karena
    // [tz.TZDateTime.from] mempertahankan momen absolut dari [DateTime] lokal.

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: initSettings);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  /// Jadwalkan ulang seluruh pengingat untuk [item] sesuai flag
  /// remindH7/H3/H1/H0 dan [Item.dueDate].
  ///
  /// Selalu membatalkan pengingat lama lebih dulu agar perubahan tanggal/flag
  /// langsung tercermin. Tidak menjadwalkan apa pun jika item sudah lunas,
  /// tidak punya tenggat, atau waktu pengingatnya sudah lewat.
  static Future<void> scheduleItemReminders(Item item) async {
    await cancelItemReminders(item.id);

    final due = item.dueDate;
    if (due == null || item.isPaid) return;

    final base = item.id.hashCode;

    await _scheduleIfFuture(
      enabled: item.remindH7,
      id: base + _offsetH7,
      when: due.subtract(const Duration(days: 7)),
      title: item.name,
      body: 'Tenggat dalam 7 hari.',
      payload: item.id,
    );
    await _scheduleIfFuture(
      enabled: item.remindH3,
      id: base + _offsetH3,
      when: due.subtract(const Duration(days: 3)),
      title: item.name,
      body: 'Tenggat dalam 3 hari.',
      payload: item.id,
    );
    await _scheduleIfFuture(
      enabled: item.remindH1,
      id: base + _offsetH1,
      when: due.subtract(const Duration(days: 1)),
      title: item.name,
      body: 'Tenggat besok.',
      payload: item.id,
    );
    await _scheduleIfFuture(
      enabled: item.remindH0,
      id: base + _offsetH0,
      when: due,
      title: item.name,
      body: 'Tenggat hari ini.',
      payload: item.id,
    );
  }

  /// Batalkan keempat slot notifikasi milik sebuah item.
  static Future<void> cancelItemReminders(String itemId) async {
    final base = itemId.hashCode;
    await _plugin.cancel(id: base + _offsetH7);
    await _plugin.cancel(id: base + _offsetH3);
    await _plugin.cancel(id: base + _offsetH1);
    await _plugin.cancel(id: base + _offsetH0);
  }

  /// Jadwalkan satu notifikasi bila [enabled] dan [when] masih di masa depan.
  static Future<void> _scheduleIfFuture({
    required bool enabled,
    required int id,
    required DateTime when,
    required String title,
    required String body,
    required String payload,
  }) async {
    if (!enabled) return;
    if (!when.isAfter(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );
}
