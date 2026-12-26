import '../models/day_almanac.dart';
import 'almanac_engine.dart';

/// 大眾版條件篩選吉日查詢條件（即查即用，不儲存個資）
class AuspiciousQuery {
  final String event;
  final DateTime startDate;
  final DateTime endDate;
  final String? excludeZodiac; // 例如 "馬"、"虎"
  final bool weekendOrHolidayOnly;

  const AuspiciousQuery({
    required this.event,
    required this.startDate,
    required this.endDate,
    this.excludeZodiac,
    this.weekendOrHolidayOnly = false,
  });
}

class AuspiciousFinder {
  static const List<String> commonEvents = [
    '嫁娶',
    '入宅',
    '開市',
    '動土',
    '安床',
    '出行',
    '理髮',
    '祈福',
    '簽約交易',
    '修造',
  ];

  static const List<String> zodiacs = [
    '鼠', '牛', '虎', '兔', '龍', '蛇', '馬', '羊', '猴', '雞', '狗', '豬',
  ];

  static List<DayAlmanac> find(
    AuspiciousQuery query, {
    Set<String> holidayDates = const {},
    Set<String> makeupDates = const {},
  }) {
    final results = <DayAlmanac>[];
    final start = DateTime(
      query.startDate.year,
      query.startDate.month,
      query.startDate.day,
    );
    final end = DateTime(
      query.endDate.year,
      query.endDate.month,
      query.endDate.day,
    );
    if (end.isBefore(start)) return results;

    final matchTerms = query.event == '簽約交易'
        ? const ['立券', '交易', '立券交易']
        : [query.event];

    for (var cur = start; !cur.isAfter(end); cur = cur.add(const Duration(days: 1))) {
      final key = _dateKey(cur);
      final isWeekend =
          cur.weekday == DateTime.saturday || cur.weekday == DateTime.sunday;
      final isOff = (isWeekend && !makeupDates.contains(key)) ||
          holidayDates.contains(key);
      if (query.weekendOrHolidayOnly && !isOff) continue;

      final day = AlmanacEngine.getDay(cur);
      final hasMatch = day.yi.any((y) => matchTerms.any((t) => y.contains(t)));
      if (!hasMatch) continue;

      if (query.excludeZodiac != null &&
          query.excludeZodiac!.isNotEmpty &&
          day.chongSha.contains('沖${query.excludeZodiac}')) {
        continue;
      }
      results.add(day);
    }
    return results;
  }

  /// 產生客戶溝通版 LINE 快篩文字
  static String formatForLine(
    AuspiciousQuery query,
    List<DayAlmanac> days, {
    int maxItems = 12,
  }) {
    final sb = StringBuffer()
      ..writeln('【看好日 · ${query.event}吉日篩選】')
      ..writeln(
        '區間：${_dateKey(query.startDate)} ～ ${_dateKey(query.endDate)}'
        '${query.excludeZodiac != null && query.excludeZodiac!.isNotEmpty ? '｜排除沖${query.excludeZodiac}' : ''}'
        '${query.weekendOrHolidayOnly ? '｜僅週末假日' : ''}',
      );
    if (days.isEmpty) {
      sb.writeln('此條件區間內暫無符合日期，建議放寬條件再查詢。');
      return sb.toString().trim();
    }
    final slice = days.take(maxItems);
    for (final d in slice) {
      sb.writeln('• ${d.solarDateText}（${d.weekdayText}）｜農曆${d.lunarDateText}｜${d.chongSha}');
    }
    if (days.length > maxItems) {
      sb.writeln('……共找到 ${days.length} 天（顯示前 $maxItems 天）');
    }
    return sb.toString().trim();
  }

  static String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
