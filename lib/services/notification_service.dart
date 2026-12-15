import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Pembungkus tipis [FlutterLocalNotificationsPlugin].
///
/// KENAPA PAKAI PENJADWALAN (schedule), BUKAN TAMPILKAN LANGSUNG (show)?
///
/// Kalau aplikasi ditutup/di-background, kode Dart kita berhenti berjalan.
/// Jadi timer kita tidak mungkin "berbunyi" sendiri. Solusinya: saat timer
/// dimulai, kita TITIPKAN jadwal ke sistem operasi. Sistem yang akan
/// memunculkan notifikasi tepat waktu, aplikasi hidup atau tidak.
/// Kalau timer di-pause/reset, jadwalnya kita batalkan.
class NotificationService {
  static const int _timerId = 1001;
  static const String _channelId = 'fokusin_timer';
  static const String _channelName = 'Timer Fokusin';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;
  bool _exactAllowed = false;

  bool get isReady => _ready;

  /// Android 14+ mencabut izin "exact alarm" secara default.
  bool get exactAlarmsAllowed => _exactAllowed;

  Future<void> init() async {
    // Web tidak mendukung zonedSchedule; di web kita pakai snackbar in-app.
    if (kIsWeb) return;

    try {
      tzdata.initializeTimeZones();

      final ok = await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      _ready = ok ?? false;

      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        // Android 13+ butuh izin runtime untuk menampilkan notifikasi.
        await android?.requestNotificationsPermission();

        // Android 14+ MENCABUT izin exact alarm secara default. Tanpa izin ini
        // alarm tetap muncul, tapi bisa bergeser beberapa menit. Memanggil
        // requestExactAlarmsPermission() membuka layar pengaturan sistem
        // ("Alarms & reminders") tempat user mengizinkannya.
        _exactAllowed = await android?.canScheduleExactNotifications() ?? false;
        if (!_exactAllowed) {
          await android?.requestExactAlarmsPermission();
          _exactAllowed =
              await android?.canScheduleExactNotifications() ?? false;
        }
        debugPrint('Notifikasi siap. Exact alarm: $_exactAllowed');
      }
    } catch (err) {
      debugPrint('Notifikasi tidak aktif: $err');
      _ready = false;
    }
  }

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription:
              'Pemberitahuan saat sesi fokus atau jeda selesai',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      );

  /// Urutan percobaan: exact dulu (tepat waktu), kalau izin ditolak
  /// jatuh ke inexact (bisa geser beberapa menit, tapi tetap muncul).
  static const List<AndroidScheduleMode> _scheduleModes = [
    AndroidScheduleMode.exactAllowWhileIdle,
    AndroidScheduleMode.inexactAllowWhileIdle,
  ];

  Future<void> schedule({
    required DateTime when,
    required String title,
    required String body,
  }) async {
    if (!_ready) return;

    // TZDateTime.from memakai INSTAN waktu, jadi tetap benar walaupun
    // zona waktu lokal tidak di-set (tz.local default UTC).
    final scheduled = tz.TZDateTime.from(when, tz.local);

    // Sudah tahu izin exact dicabut? Jangan buang waktu mencoba exact.
    final modes = _exactAllowed
        ? _scheduleModes
        : const [AndroidScheduleMode.inexactAllowWhileIdle];

    for (final mode in modes) {
      try {
        await _plugin.zonedSchedule(
          id: _timerId,
          scheduledDate: scheduled,
          notificationDetails: _details,
          androidScheduleMode: mode,
          title: title,
          body: body,
          payload: 'timer',
        );
        return;
      } on PlatformException catch (err) {
        debugPrint('Jadwal notifikasi gagal (${mode.name}): ${err.code}');
      }
    }
  }

  /// Membatalkan jadwal yang belum tampil (dan menyembunyikan yang sudah).
  Future<void> cancel() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _timerId);
    } catch (err) {
      debugPrint('Gagal membatalkan notifikasi: $err');
    }
  }

  /// Menampilkan notifikasi segera (dipakai kalau butuh, mis. tombol tes).
  Future<void> showNow({
    required String title,
    required String body,
  }) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: _timerId,
        title: title,
        body: body,
        notificationDetails: _details,
      );
    } catch (err) {
      debugPrint('Gagal menampilkan notifikasi: $err');
    }
  }
}
