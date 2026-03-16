class ScrollStat {
  const ScrollStat({
    required this.todayScrollCount,
    required this.sessionScrollCount,
    required this.breaksToday,
    required this.savedMinutes,
    required this.perAppScrolls,
    required this.snoozedToday,
    required this.dateKey,
  });

  const ScrollStat.empty({this.dateKey = ''})
      : todayScrollCount = 0,
        sessionScrollCount = 0,
        breaksToday = 0,
        savedMinutes = 0,
        perAppScrolls = const {},
        snoozedToday = false;

  final int todayScrollCount;
  final int sessionScrollCount;
  final int breaksToday;
  final int savedMinutes;
  final Map<String, int> perAppScrolls;
  final bool snoozedToday;
  final String dateKey;

  ScrollStat copyWith({
    int? todayScrollCount,
    int? sessionScrollCount,
    int? breaksToday,
    int? savedMinutes,
    Map<String, int>? perAppScrolls,
    bool? snoozedToday,
    String? dateKey,
  }) {
    return ScrollStat(
      todayScrollCount: todayScrollCount ?? this.todayScrollCount,
      sessionScrollCount: sessionScrollCount ?? this.sessionScrollCount,
      breaksToday: breaksToday ?? this.breaksToday,
      savedMinutes: savedMinutes ?? this.savedMinutes,
      perAppScrolls: perAppScrolls ?? this.perAppScrolls,
      snoozedToday: snoozedToday ?? this.snoozedToday,
      dateKey: dateKey ?? this.dateKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'todayScrollCount': todayScrollCount,
        'sessionScrollCount': sessionScrollCount,
        'breaksToday': breaksToday,
        'savedMinutes': savedMinutes,
        'perAppScrolls': perAppScrolls,
        'snoozedToday': snoozedToday,
        'dateKey': dateKey,
      };

  factory ScrollStat.fromJson(Map<String, dynamic> json) {
    final rawMap = json['perAppScrolls'] as Map<String, dynamic>? ?? const {};
    return ScrollStat(
      todayScrollCount: (json['todayScrollCount'] as num?)?.toInt() ?? 0,
      sessionScrollCount: (json['sessionScrollCount'] as num?)?.toInt() ?? 0,
      breaksToday: (json['breaksToday'] as num?)?.toInt() ?? 0,
      savedMinutes: (json['savedMinutes'] as num?)?.toInt() ?? 0,
      perAppScrolls: rawMap.map((k, v) => MapEntry(k, (v as num).toInt())),
      snoozedToday: json['snoozedToday'] as bool? ?? false,
      dateKey: json['dateKey'] as String? ?? '',
    );
  }
}
