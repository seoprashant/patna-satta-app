class GameResult {
  final String name;
  final String time;
  final String yesterday;
  final String today;

  GameResult({
    required this.name,
    required this.time,
    required this.yesterday,
    required this.today,
  });

  factory GameResult.fromJson(Map<String, dynamic> j) => GameResult(
        name: (j['game-name'] ?? '').toString(),
        time: (j['game-time'] ?? '').toString(),
        yesterday: (j['yesterday-number'] ?? 'XX').toString(),
        today: (j['today-number'] ?? 'XX').toString(),
      );

  bool get declared => today.trim().isNotEmpty && today.toUpperCase() != 'XX';
  bool get isPatna => name.toUpperCase().contains('PATNA');
}

class LiveResults {
  final String lastUpdated;
  final List<GameResult> games;

  LiveResults({required this.lastUpdated, required this.games});

  factory LiveResults.fromJson(Map<String, dynamic> j) => LiveResults(
        lastUpdated: (j['last_updated'] ?? '').toString(),
        games: ((j['games'] ?? []) as List)
            .map((g) => GameResult.fromJson(g as Map<String, dynamic>))
            .toList(),
      );
}

class MonthChart {
  final String key; // "2026-07"
  final String year;
  final String month;
  // date ("01".."31") -> { gameName -> number }
  final Map<String, Map<String, String>> chart;

  MonthChart({
    required this.key,
    required this.year,
    required this.month,
    required this.chart,
  });

  factory MonthChart.fromJson(String key, Map<String, dynamic> j) {
    final chart = <String, Map<String, String>>{};
    final raw = (j['chart'] ?? {}) as Map<String, dynamic>;
    raw.forEach((date, games) {
      chart[date] = (games as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v.toString()));
    });
    return MonthChart(
      key: key,
      year: (j['year'] ?? '').toString(),
      month: (j['month'] ?? '').toString(),
      chart: chart,
    );
  }

  String get label => '$month $year';

  /// Saare games ke naam, jis order mein pehli baar dikhe
  List<String> get gameNames {
    final names = <String>[];
    for (final day in chart.values) {
      for (final g in day.keys) {
        if (!names.contains(g)) names.add(g);
      }
    }
    return names;
  }

  List<String> get sortedDates {
    final d = chart.keys.toList();
    d.sort();
    return d;
  }
}
