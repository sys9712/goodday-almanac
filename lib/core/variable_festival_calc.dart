import 'package:lunar/lunar.dart';

import '../utils/date_format.dart';

/// 宗教與民俗節慶 8 大預設分類
enum FestivalCategory {
  buddhism('buddhism', '佛教節慶', true),
  taoism('taoism', '道教節慶', true),
  folk('folk', '民間信仰', true),
  yikuantao('yikuantao', '一貫道', false),
  christianity('christianity', '基督教', false),
  catholicism('catholicism', '天主教', false),
  islam('islam', '伊斯蘭教', false),
  other('other', '多元文化', false);

  final String key;
  final String label;
  final bool defaultEnabled;
  const FestivalCategory(this.key, this.label, this.defaultEnabled);

  static FestivalCategory fromKey(String key) =>
      FestivalCategory.values.firstWhere(
        (e) => e.key == key,
        orElse: () => FestivalCategory.other,
      );
}

class FestivalItem {
  final String id;
  final FestivalCategory category;
  final String name;
  final String calendar; // lunar | solar | variable
  final int? month;
  final int? day;
  final String note;

  const FestivalItem({
    required this.id,
    required this.category,
    required this.name,
    required this.calendar,
    this.month,
    this.day,
    this.note = '',
  });

  factory FestivalItem.fromJson(Map<String, dynamic> j) => FestivalItem(
        id: j['id'] as String? ?? '',
        category: FestivalCategory.fromKey(j['category'] as String? ?? 'other'),
        name: j['name'] as String? ?? '',
        calendar: j['calendar'] as String? ?? 'solar',
        month: j['month'] as int?,
        day: j['day'] as int?,
        note: j['note'] as String? ?? '',
      );
}

/// 宗教與變動日期節慶計算（含 Computus 復活節、感恩節、農曆小月 30→29、伊斯蘭曆對照）
class VariableFestivalCalc {
  /// Meeus/Jones/Butcher 西方復活節 Computus 演算法（1900–2100 精準離線計算）
  static DateTime computeEaster(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(year, month, day);
  }

  /// 11 月第 4 個星期四（感恩節）
  static DateTime computeThanksgiving(int year) {
    final nov1 = DateTime(year, 11, 1);
    final offset = (DateTime.thursday - nov1.weekday + 7) % 7;
    return DateTime(year, 11, 1 + offset + 21);
  }

  /// 伊斯蘭教主要節慶近似公曆對照表（因新月觀測各地可能 ±1 天差異）
  static const Map<String, Map<int, String>> islamicYearOverrides = {
    'islam_ramadan_start': {
      2025: '2025-03-01',
      2026: '2026-02-18',
      2027: '2027-02-08',
      2028: '2028-01-28',
    },
    'islam_eid_al_fitr': {
      2025: '2025-03-31',
      2026: '2026-03-20',
      2027: '2027-03-10',
      2028: '2028-02-27',
    },
    'islam_eid_al_adha': {
      2025: '2025-06-07',
      2026: '2026-05-27',
      2027: '2027-05-17',
      2028: '2028-05-05',
    },
    'islam_mawlid': {
      2025: '2025-09-05',
      2026: '2026-08-26',
      2027: '2027-08-15',
      2028: '2028-08-03',
    },
    'islam_new_year': {
      2025: '2025-06-27',
      2026: '2026-06-17',
      2027: '2027-06-06',
      2028: '2028-05-25',
    },
  };

  /// 解析單一節慶在指定國曆年份之對應日期（農曆小月 30→29 自動調整）。
  ///
  /// 農曆節慶需同時嘗試 `solarYear - 1` 與 `solarYear`，否則農曆 11–12 月
  /// 落在隔年 1–2 月的節日（如臘八節、尾牙、送神日）會被錯算成下一個西元年。
  static DateTime? resolveForYear(FestivalItem item, int solarYear) {
    if (item.calendar == 'solar' && item.month != null && item.day != null) {
      return DateTime(solarYear, item.month!, item.day!);
    }
    if (item.calendar == 'lunar' && item.month != null && item.day != null) {
      for (final lunarYear in [solarYear - 1, solarYear]) {
        try {
          final lm = LunarMonth.fromYm(lunarYear, item.month!);
          if (lm == null) continue;
          final maxDay = lm.getDayCount();
          final targetDay = (item.day == 30 && maxDay == 29) ? 29 : item.day!;
          final s = Lunar.fromYmd(lunarYear, item.month!, targetDay).getSolar();
          final dt = DateTime(s.getYear(), s.getMonth(), s.getDay());
          if (dt.year == solarYear) return dt;
        } catch (_) {
          continue;
        }
      }
      return null;
    }
    if (item.calendar == 'variable') {
      final easter = computeEaster(solarYear);
      switch (item.id) {
        case 'christianity_easter':
          return easter;
        case 'christianity_palm_sunday':
          return addCalendarDays(easter, -7);
        case 'christianity_good_friday':
          return addCalendarDays(easter, -2);
        case 'christianity_pentecost':
          return addCalendarDays(easter, 49);
        case 'catholicism_ash_wednesday':
          return addCalendarDays(easter, -46);
        case 'catholicism_ascension':
          return addCalendarDays(easter, 39);
        case 'christianity_thanksgiving':
          return computeThanksgiving(solarYear);
        default:
          final override = islamicYearOverrides[item.id]?[solarYear];
          if (override != null) return DateTime.tryParse(override);
      }
    }
    return null;
  }

  /// 回傳指定國曆日期所命中之所有已開啟節慶（同日多分類並列，不覆蓋）
  static List<FestivalItem> matchDate(
    DateTime date,
    List<FestivalItem> items,
    Set<String> enabledCategories,
  ) {
    final lunar = Solar.fromYmdHms(date.year, date.month, date.day, 12, 0, 0).getLunar();
    final isLeap = lunar.getMonth() < 0;
    final lMonth = lunar.getMonth().abs();
    final lDay = lunar.getDay();
    final daysInMonth = LunarMonth.fromYm(lunar.getYear(), lMonth)?.getDayCount() ?? 30;
    final out = <FestivalItem>[];

    for (final item in items) {
      if (!enabledCategories.contains(item.category.key)) continue;
      if (item.calendar == 'solar') {
        if (item.month == date.month && item.day == date.day) out.add(item);
      } else if (item.calendar == 'lunar' && !isLeap) {
        final targetDay = (item.day == 30 && daysInMonth == 29) ? 29 : item.day;
        if (item.month == lMonth && targetDay == lDay) out.add(item);
      } else if (item.calendar == 'variable') {
        final resolved = resolveForYear(item, date.year);
        if (resolved != null &&
            resolved.year == date.year &&
            resolved.month == date.month &&
            resolved.day == date.day) {
          out.add(item);
        }
      }
    }
    return out;
  }
}
