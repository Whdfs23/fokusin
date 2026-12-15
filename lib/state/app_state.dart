import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_stats.dart';
import '../models/settings.dart';
import '../models/task.dart';
import '../services/notification_service.dart';
import '../utils/format.dart';

/// Pesan singkat untuk ditampilkan sebagai SnackBar saat sesi selesai.
class AppAlert {
  const AppAlert({
    required this.title,
    required this.message,
    required this.isBreak,
  });

  final String title;
  final String message;
  final bool isBreak;
}

/// Satu-satunya sumber kebenaran (single source of truth) aplikasi.
///
/// Pola: ubah state -> _save() -> notifyListeners().
/// Widget memakai [ListenableBuilder] untuk ikut berubah.
class AppState extends ChangeNotifier {
  AppState(this._prefs, this._notifications) {
    _load();
    _rollDayIfNeeded();
  }

  static const String _storageKey = 'fokusin.v1';

  final SharedPreferences _prefs;
  final NotificationService _notifications;

  /// Dipakai UI untuk menampilkan notifikasi (SnackBar).
  final ValueNotifier<AppAlert?> alert = ValueNotifier<AppAlert?>(null);

  List<Task> tasks = <Task>[];
  Settings settings = Settings();
  DailyStats stats = DailyStats.empty();
  TaskFilter filter = TaskFilter.all;
  String? activeTaskId;

  // --- timer ---
  TimerMode mode = TimerMode.work;
  Duration remaining = const Duration(minutes: 25);
  bool running = false;
  DateTime? endAt;
  int cycle = 0;

  Timer? _ticker;
  int _lastShownSecond = -1;
  bool _resumed = false;

  // ------------------------------------------------------------
  // Nilai turunan
  // ------------------------------------------------------------

  Task? get activeTask {
    final i = tasks.indexWhere((t) => t.id == activeTaskId);
    return i == -1 ? null : tasks[i];
  }

  int get openTaskCount => tasks.where((t) => !t.done).length;
  int get doneTaskCount => tasks.where((t) => t.done).length;

  Duration durationFor(TimerMode m) {
    final minutes = switch (m) {
      TimerMode.work => settings.work,
      TimerMode.shortBreak => settings.shortBreak,
      TimerMode.longBreak => settings.longBreak,
    };
    return Duration(minutes: minutes < 1 ? 1 : minutes);
  }

  // ------------------------------------------------------------
  // Tugas
  // ------------------------------------------------------------

  void addTask(String title, Priority priority) {
    final clean = title.trim();
    if (clean.isEmpty) return;
    tasks.add(Task(
      id: Task.newId(),
      title: clean,
      priority: priority,
      createdAt: DateTime.now(),
    ));
    _save();
    notifyListeners();
  }

  void toggleTask(String id) {
    final i = tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;

    final task = tasks[i];
    _rollDayIfNeeded();
    task.done = !task.done;

    stats.tasksDone += task.done ? 1 : -1;
    if (stats.tasksDone < 0) stats.tasksDone = 0;

    if (task.done && activeTaskId == id) activeTaskId = null;

    _save();
    notifyListeners();
  }

  /// Menghapus tugas dan mengembalikannya (untuk fitur "urungkan").
  Task? deleteTask(String id) {
    final i = tasks.indexWhere((t) => t.id == id);
    if (i == -1) return null;

    final removed = tasks.removeAt(i);
    if (activeTaskId == id) activeTaskId = null;

    _save();
    notifyListeners();
    return removed;
  }

  void restoreTask(Task task) {
    tasks.add(task);
    _save();
    notifyListeners();
  }

  void setActiveTask(String id) {
    activeTaskId = activeTaskId == id ? null : id;
    _save();
    notifyListeners();
  }

  void clearDone() {
    tasks.removeWhere((t) => t.done);
    _save();
    notifyListeners();
  }

  void setFilter(TaskFilter next) {
    filter = next;
    _save();
    notifyListeners();
  }

  // ------------------------------------------------------------
  // Timer
  // ------------------------------------------------------------

  void startTimer() {
    if (running) return;
    if (remaining <= Duration.zero) remaining = durationFor(mode);

    running = true;
    endAt = DateTime.now().add(remaining);
    _lastShownSecond = -1;
    _startTicker();
    unawaited(_scheduleForCurrent(endAt!));

    _save();
    notifyListeners();
  }

  void pauseTimer() {
    if (!running) return;

    final end = endAt;
    if (end != null) {
      final left = end.difference(DateTime.now());
      remaining = left.isNegative ? Duration.zero : left;
    }
    running = false;
    endAt = null;
    _stopTicker();
    unawaited(_notifications.cancel());

    _save();
    notifyListeners();
  }

  void toggleTimer() => running ? pauseTimer() : startTimer();

  void resetTimer() {
    _stopTicker();
    running = false;
    endAt = null;
    remaining = durationFor(mode);
    unawaited(_notifications.cancel());
    _save();
    notifyListeners();
  }

  void setMode(TimerMode next) {
    _stopTicker();
    mode = next;
    running = false;
    endAt = null;
    remaining = durationFor(next);
    unawaited(_notifications.cancel());
    _save();
    notifyListeners();
  }

  /// Titipkan jadwal notifikasi ke sistem operasi untuk sesi yang baru dimulai.
  Future<void> _scheduleForCurrent(DateTime end) async {
    if (!settings.systemNotify) return;

    final every = settings.longEvery < 1 ? 1 : settings.longEvery;
    final isWork = mode == TimerMode.work;
    final longDue = (cycle + 1) % every == 0;

    await _notifications.schedule(
      when: end,
      title: isWork ? 'Sesi fokus selesai 🍅' : 'Jeda selesai ⏰',
      body: isWork
          ? (longDue
              ? 'Kerja bagus! Waktunya jeda panjang.'
              : 'Istirahat sebentar, lalu lanjut lagi.')
          : 'Siap fokus lagi?',
    );
  }

  void _startTicker() {
    _stopTicker();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final end = endAt;
      if (!running || end == null) return;

      final left = end.difference(DateTime.now());

      if (left <= Duration.zero) {
        remaining = Duration.zero;
        notifyListeners();
        _finishSession();
        return;
      }

      remaining = left;

      // Cukup render ulang saat angka detiknya berubah (hemat kerja UI).
      final sec = (left.inMilliseconds / 1000).ceil();
      if (sec != _lastShownSecond) {
        _lastShownSecond = sec;
        notifyListeners();
      }
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _finishSession({bool silent = false}) {
    final finished = mode;

    _stopTicker();
    running = false;
    endAt = null;
    _rollDayIfNeeded();

    late String title;
    late String message;

    if (finished == TimerMode.work) {
      stats.sessions += 1;
      stats.minutes += settings.work;

      if (activeTaskId != null) {
        final i = tasks.indexWhere((t) => t.id == activeTaskId);
        if (i != -1) tasks[i].pomodoros += 1;
      }

      cycle += 1;
      final every = settings.longEvery < 1 ? 1 : settings.longEvery;
      final longDue = cycle % every == 0;

      mode = longDue ? TimerMode.longBreak : TimerMode.shortBreak;
      title = 'Sesi fokus selesai 🍅';
      message = longDue
          ? 'Kerja bagus! Waktunya jeda panjang.'
          : 'Istirahat sebentar, lalu lanjut lagi.';
    } else {
      mode = TimerMode.work;
      title = 'Jeda selesai ⏰';
      message = 'Siap fokus lagi?';
    }

    remaining = durationFor(mode);
    _save();

    if (!silent) {
      if (settings.vibrate) HapticFeedback.mediumImpact();
      if (settings.sound) SystemSound.play(SystemSoundType.alert);
      alert.value = AppAlert(
        title: title,
        message: message,
        isBreak: finished == TimerMode.work,
      );
      if (settings.autoStart) startTimer();
    } else {
      // Sesi sudah lewat waktu ketika aplikasi tertutup:
      // notifikasi sudah tampil dari sistem, jadi bersihkan sisa jadwalnya.
      unawaited(_notifications.cancel());
    }

    notifyListeners();
  }

  /// Dipanggil sekali saat layar pertama dibuka: lanjutkan timer yang
  /// masih berjalan, atau selesaikan sesi yang sudah lewat waktunya.
  void resumeIfNeeded() {
    if (_resumed) return;
    _resumed = true;

    _rollDayIfNeeded();

    final end = endAt;
    if (!running || end == null) {
      notifyListeners();
      return;
    }

    final left = end.difference(DateTime.now());
    if (left <= Duration.zero) {
      remaining = Duration.zero;
      _finishSession(silent: true);
    } else {
      remaining = left;
      _startTicker();
    }
    notifyListeners();
  }

  // ------------------------------------------------------------
  // Pengaturan & reset
  // ------------------------------------------------------------

  void updateSettings(Settings next) {
    final previousSystemNotify = settings.systemNotify;
    settings = next;

    if (!settings.systemNotify) {
      unawaited(_notifications.cancel());
    } else if (!previousSystemNotify && running && endAt != null) {
      // Baru diaktifkan di tengah sesi berjalan -> jadwalkan sekarang.
      unawaited(_scheduleForCurrent(endAt!));
    }

    // Kalau timer sedang berhenti, sesuaikan durasi yang jadi kebesaran.
    if (!running) {
      final full = durationFor(mode);
      if (remaining > full || remaining <= Duration.zero) {
        remaining = full;
      }
    }

    _save();
    notifyListeners();
  }

  Future<void> resetAll() async {
    await _prefs.remove(_storageKey);
    unawaited(_notifications.cancel());

    _stopTicker();
    tasks = <Task>[];
    settings = Settings();
    stats = DailyStats.empty();
    filter = TaskFilter.all;
    activeTaskId = null;
    mode = TimerMode.work;
    running = false;
    endAt = null;
    cycle = 0;
    remaining = durationFor(mode);

    notifyListeners();
  }

  // ------------------------------------------------------------
  // Simpan / muat
  // ------------------------------------------------------------

  void _rollDayIfNeeded() {
    if (stats.dateKey != todayKey()) {
      stats = DailyStats.empty();
    }
  }

  Map<String, dynamic> _toJson() => {
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'settings': settings.toJson(),
        'stats': stats.toJson(),
        'activeTaskId': activeTaskId,
        'filter': filter.name,
        'timer': {
          'mode': mode.name,
          'remaining': remaining.inSeconds,
          'running': running,
          'endAt': endAt?.millisecondsSinceEpoch,
          'cycle': cycle,
        },
      };

  void _save() {
    unawaited(_prefs.setString(_storageKey, jsonEncode(_toJson())));
  }

  void _load() {
    try {
      final raw = _prefs.getString(_storageKey);
      if (raw == null) return;

      final map = jsonDecode(raw) as Map<String, dynamic>;

      tasks = (map['tasks'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();

      final rawSettings = map['settings'];
      if (rawSettings is Map<String, dynamic>) {
        settings = Settings.fromJson(rawSettings);
      }

      final rawStats = map['stats'];
      if (rawStats is Map<String, dynamic>) {
        stats = DailyStats.fromJson(rawStats);
      }

      activeTaskId = map['activeTaskId'] as String?;

      final rawFilter = map['filter'];
      filter = TaskFilter.values.firstWhere(
        (f) => f.name == rawFilter,
        orElse: () => TaskFilter.all,
      );

      final rawTimer = map['timer'];
      if (rawTimer is Map<String, dynamic>) {
        mode = TimerMode.values.firstWhere(
          (m) => m.name == rawTimer['mode'],
          orElse: () => TimerMode.work,
        );
        remaining = Duration(
          seconds: (rawTimer['remaining'] as num?)?.toInt() ??
              durationFor(mode).inSeconds,
        );
        running = rawTimer['running'] == true;
        final endMs = (rawTimer['endAt'] as num?)?.toInt();
        endAt = endMs == null ? null : DateTime.fromMillisecondsSinceEpoch(endMs);
        cycle = (rawTimer['cycle'] as num?)?.toInt() ?? 0;

        if (!running) endAt = null;
      }
    } catch (err) {
      debugPrint('Data tersimpan rusak, mulai dari awal: $err');
    }
  }

  @override
  void dispose() {
    _stopTicker();
    alert.dispose();
    super.dispose();
  }
}
