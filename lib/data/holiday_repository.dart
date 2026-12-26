import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/variable_festival_calc.dart';

class HolidayItem {
  final String date; // YYYY-MM-DD
  final String name;
  final String type; // national_holiday | makeup_work
  final bool isOffDay;
  final String region;

  const HolidayItem({
    required this.date,
    required this.name,
    required this.type,
    required this.isOffDay,
    required this.region,
  });

  factory HolidayItem.fromJson(Map<String, dynamic> j, String region) =>
      HolidayItem(
        date: j['date'] as String? ?? '',
        name: j['name'] as String? ?? '',
        type: j['type'] as String? ?? 'national_holiday',
        isOffDay: j['isOffDay'] == true,
        region: region,
      );
}

/// 離線優先多區域假日與宗教節慶倉儲（缺失年份自動降級不崩潰）
class HolidayRepository {
  static final Map<String, List<HolidayItem>> _yearCache = {};
  static List<FestivalItem>? _festivalCache;

  static Future<List<HolidayItem>> loadHolidays(String region, int year) async {
    final key = '${region.toUpperCase()}_$year';
    if (_yearCache.containsKey(key)) return _yearCache[key]!;
    try {
      final raw = await rootBundle.loadString(
        'assets/data/holidays/${region.toLowerCase()}_$year.json',
      );
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final list = (map['items'] as List<dynamic>? ?? [])
          .map((e) => HolidayItem.fromJson(e as Map<String, dynamic>, region))
          .toList(growable: false);
      _yearCache[key] = list;
      return list;
    } catch (_) {
      _yearCache[key] = const [];
      return const [];
    }
  }

  /// 合併主要區域與附加區域假日（依日期分組，主區域排前）
  static Future<Map<String, List<HolidayItem>>> loadMergedByDate({
    required String primaryRegion,
    required Set<String> additionalRegions,
    required int year,
  }) async {
    final merged = <String, List<HolidayItem>>{};
    final order = [
      primaryRegion,
      ...additionalRegions.where((r) => r != primaryRegion),
    ];
    for (final region in order) {
      final list = await loadHolidays(region, year);
      for (final h in list) {
        merged.putIfAbsent(h.date, () => []).add(h);
      }
    }
    return merged;
  }

  static Future<Set<String>> offDaySet(String region, int year) async {
    final items = await loadHolidays(region, year);
    return items.where((e) => e.isOffDay).map((e) => e.date).toSet();
  }

  static Future<Set<String>> makeupDaySet(String region, int year) async {
    final items = await loadHolidays(region, year);
    return items.where((e) => e.type == 'makeup_work').map((e) => e.date).toSet();
  }

  static Future<List<FestivalItem>> loadFestivals() async {
    if (_festivalCache != null) return _festivalCache!;
    try {
      final raw = await rootBundle.loadString(
        'assets/data/festivals/religious_festivals.json',
      );
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => FestivalItem.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
      _festivalCache = list;
      return list;
    } catch (_) {
      return const [];
    }
  }
}
