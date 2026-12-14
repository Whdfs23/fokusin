import 'dart:math';

import 'package:material_ui/material_ui.dart';

enum TimerMode { work, shortBreak, longBreak }

extension TimerModeX on TimerMode {
  String get label => switch (this) {
        TimerMode.work => 'Fokus',
        TimerMode.shortBreak => 'Jeda Pendek',
        TimerMode.longBreak => 'Jeda Panjang',
      };
}

enum TaskFilter { all, active, done }

extension TaskFilterX on TaskFilter {
  String get label => switch (this) {
        TaskFilter.all => 'Semua',
        TaskFilter.active => 'Aktif',
        TaskFilter.done => 'Selesai',
      };
}

enum Priority { low, mid, high }

extension PriorityX on Priority {
  String get label => switch (this) {
        Priority.low => 'Rendah',
        Priority.mid => 'Sedang',
        Priority.high => 'Tinggi',
      };

  Color get color => switch (this) {
        Priority.low => const Color(0xFF9FE3C4),
        Priority.mid => const Color(0xFFFFD58A),
        Priority.high => const Color(0xFFFF9A9A),
      };

  /// Makin kecil makin didahulukan.
  int get rank => switch (this) {
        Priority.high => 0,
        Priority.mid => 1,
        Priority.low => 2,
      };
}

class Task {
  Task({
    required this.id,
    required this.title,
    required this.priority,
    required this.createdAt,
    this.done = false,
    this.pomodoros = 0,
  });

  final String id;
  String title;
  Priority priority;
  bool done;
  int pomodoros;
  final DateTime createdAt;

  static String newId() {
    final rnd = Random().nextInt(1 << 20).toRadixString(36);
    return 't${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}$rnd';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.name,
        'done': done,
        'pomodoros': pomodoros,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String? ?? Task.newId(),
        title: j['title'] as String? ?? '(tanpa judul)',
        priority: Priority.values.firstWhere(
          (p) => p.name == j['priority'],
          orElse: () => Priority.mid,
        ),
        done: j['done'] == true,
        pomodoros: (j['pomodoros'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          (j['createdAt'] as num?)?.toInt() ??
              DateTime.now().millisecondsSinceEpoch,
        ),
      );
}
