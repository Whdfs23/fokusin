import '../utils/format.dart';

class DailyStats {
  DailyStats({
    required this.dateKey,
    this.sessions = 0,
    this.minutes = 0,
    this.tasksDone = 0,
  });

  factory DailyStats.empty() => DailyStats(dateKey: todayKey());

  final String dateKey;
  int sessions;
  int minutes;
  int tasksDone;

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'sessions': sessions,
        'minutes': minutes,
        'tasksDone': tasksDone,
      };

  factory DailyStats.fromJson(Map<String, dynamic> j) => DailyStats(
        dateKey: j['dateKey'] as String? ?? todayKey(),
        sessions: (j['sessions'] as num?)?.toInt() ?? 0,
        minutes: (j['minutes'] as num?)?.toInt() ?? 0,
        tasksDone: (j['tasksDone'] as num?)?.toInt() ?? 0,
      );
}
