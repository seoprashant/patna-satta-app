import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Wahi JSON jo website use karti hai — GitHub par scraper har 5 min update karta hai
const _resultsUrl =
    'https://raw.githubusercontent.com/seoprashant/Satta-Scraper/master/results.json';
const _chartsUrl =
    'https://raw.githubusercontent.com/seoprashant/Satta-Scraper/master/all_charts.json';

class Api {
  /// Network se fetch karo; fail ho to last cached copy use karo (offline support)
  static Future<String> _fetchWithCache(String url, String cacheKey) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final res = await http
          .get(Uri.parse(url), headers: {'Cache-Control': 'no-cache'})
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200 && res.body.isNotEmpty) {
        await prefs.setString(cacheKey, res.body);
        return res.body;
      }
    } catch (_) {
      // ignore — cache fallback neeche
    }
    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.isNotEmpty) return cached;
    throw Exception('Internet nahi hai aur koi purana data bhi nahi mila');
  }

  static Future<LiveResults> fetchResults() async {
    final body = await _fetchWithCache(_resultsUrl, 'cache_results');
    return LiveResults.fromJson(jsonDecode(body) as Map<String, dynamic>);
  }

  static Future<List<MonthChart>> fetchCharts() async {
    final body = await _fetchWithCache(_chartsUrl, 'cache_charts');
    final j = jsonDecode(body) as Map<String, dynamic>;
    final months = (j['months'] ?? {}) as Map<String, dynamic>;
    final list = months.entries
        .map((e) => MonthChart.fromJson(e.key, e.value as Map<String, dynamic>))
        .toList();
    // Latest month sabse pehle
    list.sort((a, b) => b.key.compareTo(a.key));
    return list;
  }
}
