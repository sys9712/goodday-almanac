import 'package:lunar/lunar.dart';

import '../utils/date_format.dart';
import 'almanac_engine.dart';
import 'auspicious_finder.dart';
import 'variable_festival_calc.dart';

class QuickSearchResult {
  final DateTime date;
  final String title;
  final String subtitle;

  const QuickSearchResult({
    required this.date,
    required this.title,
    required this.subtitle,
  });
}

/// 離線萬能快捷搜尋引擎（支援國曆日期、農曆月日、下個初一/十五、節慶與「搬家 週末」）
class QuickSearchEngine {
  static const Map<String, String> _aliases = {
    '搬家': '入宅',
    '喬遷': '移徙',
    '結婚': '嫁娶',
    '開店': '開市',
    '開幕': '開市',
    '剪髮': '理髮',
    '裝潢': '修造',
    '旅遊': '出行',
    '拜拜': '祈福',
    '簽約': '簽約交易',
  };

  static List<QuickSearchResult> search({
    required String query,
    required DateTime today,
    List<FestivalItem> festivals = const [],
    Set<String> holidayDates = const {},
    Set<String> makeupDates = const {},
    int maxResults = 10,
  }) {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final base = DateTime(today.year, today.month, today.day);
    final results = <QuickSearchResult>[];

    // 1. 直接輸入國曆日期 YYYY-MM-DD 或 YYYY/MM/DD
    final solarMatch = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(q);
    if (solarMatch != null) {
      final y = int.parse(solarMatch.group(1)!);
      final m = int.parse(solarMatch.group(2)!);
      final d = int.parse(solarMatch.group(3)!);
      if (y >= AlmanacEngine.minYear && y <= AlmanacEngine.maxYear) {
        final date = DateTime(y, m, d);
        final info = AlmanacEngine.getDay(date);
        return [
          QuickSearchResult(
            date: date,
            title: info.solarDateText,
            subtitle: '農曆${info.lunarDateText} · ${info.chongSha}',
          ),
        ];
      }
    }

    // 2. 下個初一 / 下個十五
    if (q.contains('初一') || q.contains('十五')) {
      final targetDay = q.contains('十五') ? 15 : 1;
      for (var i = 0; i < 40; i++) {
        final cur = addCalendarDays(base, i);
        final info = AlmanacEngine.getDay(cur);
        if (info.lunarDay == targetDay) {
          results.add(QuickSearchResult(
            date: cur,
            title: '${info.solarDateText}（${targetDay == 1 ? '初一' : '十五'}）',
            subtitle: '農曆${info.lunarDateText} · ${info.chongSha}',
          ));
          if (results.length >= 2) break;
        }
      }
      if (results.isNotEmpty) return results;
    }

    // 3. 農曆 M月D 或 農曆M/D（從 base.year - 1 起找，修正年初搜尋農曆 11–12 月會跳到隔年的問題）
    final lunarMatch = RegExp(r'農曆\s*(\d{1,2})[月/](\d{1,2})').firstMatch(q);
    if (lunarMatch != null) {
      final m = int.parse(lunarMatch.group(1)!);
      final d = int.parse(lunarMatch.group(2)!);
      if (m >= 1 && m <= 12 && d >= 1 && d <= 30) {
        for (final lunarYear in [base.year - 1, base.year, base.year + 1]) {
          if (lunarYear < AlmanacEngine.minYear ||
              lunarYear > AlmanacEngine.maxYear) {
            continue;
          }
          final lm = LunarMonth.fromYm(lunarYear, m);
          if (lm == null) continue;
          final safeDay = (d == 30 && lm.getDayCount() == 29) ? 29 : d;
          try {
            final solar = AlmanacEngine.lunarToSolar(
              year: lunarYear,
              month: m,
              day: safeDay,
            );
            if (!solar.isBefore(base)) {
              final info = AlmanacEngine.getDay(solar);
              return [
                QuickSearchResult(
                  date: solar,
                  title: '農曆 $m 月 $d 日 → ${info.solarDateText}',
                  subtitle: '${info.weekdayText} · ${info.chongSha}',
                ),
              ];
            }
          } catch (_) {}
        }
      }
    }

    // 4. 節慶名稱模糊比對
    for (final f in festivals) {
      if (f.name.contains(q)) {
        var target = VariableFestivalCalc.resolveForYear(f, base.year);
        if (target != null && target.isBefore(base)) {
          target = VariableFestivalCalc.resolveForYear(f, base.year + 1);
        }
        if (target != null) {
          results.add(QuickSearchResult(
            date: target,
            title: f.name,
            subtitle: '${target.year}/${target.month}/${target.day} · ${f.category.label}',
          ));
        }
      }
    }

    // 5. 事件吉日解析（例：「搬家 週末」「開市 排除虎」）
    String? matchedEvent;
    for (final e in AuspiciousFinder.commonEvents) {
      if (q.contains(e)) {
        matchedEvent = e;
        break;
      }
    }
    if (matchedEvent == null) {
      for (final entry in _aliases.entries) {
        if (q.contains(entry.key)) {
          matchedEvent = entry.value;
          break;
        }
      }
    }
    if (matchedEvent != null) {
      final weekendOnly = q.contains('週末') || q.contains('假日');
      String? excludeZodiac;
      final zMatch = RegExp(r'排除([鼠牛虎兔龍蛇馬羊猴雞狗豬])').firstMatch(q);
      if (zMatch != null) excludeZodiac = zMatch.group(1);

      final hits = AuspiciousFinder.find(
        AuspiciousQuery(
          event: matchedEvent,
          startDate: base,
          endDate: addCalendarDays(base, 60),
          excludeZodiac: excludeZodiac,
          weekendOrHolidayOnly: weekendOnly,
        ),
        holidayDates: holidayDates,
        makeupDates: makeupDates,
      );
      for (final d in hits.take(maxResults)) {
        results.add(QuickSearchResult(
          date: d.solarDate,
          title: '宜$matchedEvent · ${d.solarDateText}（${d.weekdayText}）',
          subtitle: '農曆${d.lunarDateText} · ${d.chongSha}',
        ));
      }
    }

    // 6. 節氣比對（往後掃 366 天）
    if (results.isEmpty && q.length >= 2) {
      for (var i = 0; i < 366; i++) {
        final cur = addCalendarDays(base, i);
        final info = AlmanacEngine.getDay(cur);
        if (info.solarTerm != null && info.solarTerm!.contains(q)) {
          results.add(QuickSearchResult(
            date: cur,
            title: '${info.solarTerm} · ${info.solarDateText}',
            subtitle: info.nextSolarTermHint,
          ));
          break;
        }
      }
    }

    return results.take(maxResults).toList();
  }
}
