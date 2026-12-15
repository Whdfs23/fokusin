class Settings {
  Settings({
    this.work = 25,
    this.shortBreak = 5,
    this.longBreak = 15,
    this.longEvery = 4,
    this.autoStart = false,
    this.sound = true,
    this.vibrate = true,
    this.systemNotify = true,
  });

  int work;
  int shortBreak;
  int longBreak;
  int longEvery;
  bool autoStart;
  bool sound;
  bool vibrate;
  bool systemNotify;

  Settings copyWith({
    int? work,
    int? shortBreak,
    int? longBreak,
    int? longEvery,
    bool? autoStart,
    bool? sound,
    bool? vibrate,
    bool? systemNotify,
  }) {
    return Settings(
      work: work ?? this.work,
      shortBreak: shortBreak ?? this.shortBreak,
      longBreak: longBreak ?? this.longBreak,
      longEvery: longEvery ?? this.longEvery,
      autoStart: autoStart ?? this.autoStart,
      sound: sound ?? this.sound,
      vibrate: vibrate ?? this.vibrate,
      systemNotify: systemNotify ?? this.systemNotify,
    );
  }

  Map<String, dynamic> toJson() => {
        'work': work,
        'shortBreak': shortBreak,
        'longBreak': longBreak,
        'longEvery': longEvery,
        'autoStart': autoStart,
        'sound': sound,
        'vibrate': vibrate,
        'systemNotify': systemNotify,
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        work: _clamp(j['work'], 1, 180, 25),
        shortBreak: _clamp(j['shortBreak'], 1, 60, 5),
        longBreak: _clamp(j['longBreak'], 1, 90, 15),
        longEvery: _clamp(j['longEvery'], 1, 12, 4),
        autoStart: j['autoStart'] == true,
        sound: j['sound'] != false,
        vibrate: j['vibrate'] != false,
        systemNotify: j['systemNotify'] != false,
      );
}

int _clamp(dynamic value, int min, int max, int fallback) {
  final n = value is num ? value.toInt() : fallback;
  if (n < min) return min;
  if (n > max) return max;
  return n;
}
