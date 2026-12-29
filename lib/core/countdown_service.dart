import 'package:lunar/lunar.dart';

import '../utils/date_format.dart';
import 'variable_festival_calc.dart';

class CountdownItem {
  final String id;
  final String title;
  final String subtitle;
  final DateTime date;
  final int daysLeft;
  final bool pinned;

  const CountdownItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.daysLeft,
    this.pinned = false,
  });
}

class CustomDateRef {
  final String id;
  final String title;
  final String calendarType; // solar | lunar
  final int? year;
  final int month;
  final int day;
  final bool repeatYearly;
  final bool isLeapMonth;
  final bool pinned;

  const CustomDateRef({
    required this.id,
    required this.title,
    required this.calendarType,
    this.year,
    required this.month,
    required this.day,
    required this.repeatYearly,
    this.isLeapMonth = false,
    this.pinned = false,
  });
}

/// 計算近期即將到來之節日與自訂日期倒數（釘選項目置頂）
class CountdownService {
  static List<CountdownItem> upcoming({
    required DateTime today,
    required List<FestivalItem> festivals,
    required Set<String> enabledCategories,
    List<CustomDateRef> customDates = const [],
    int maxItems = 12,
  }) {
    final base = DateTime(today.year, today.month, today.day);
    final items = <CountdownItem>[];

    // 1. 宗教與民俗節慶
    for (final f in festivals) {
      if (!enabledCategories.contains(f.category.key)) continue;
      DateTime? target = VariableFestivalCalc.resolveForYear(f, base.year);
      if (target != null && target.isBefore(base)) {
        target = VariableFestivalCalc.resolveForYear(f, base.year + 1);
      }
      if (target == null) continue;
      final diff = calendarDaysBetween(base, target);
      if (diff >= 0 && diff <= 180) {
        items.add(CountdownItem(
          id: f.id,
          title: f.name,
          subtitle: '${f.category.label} · ${target.month}/${target.day}',
          date: target,
          daysLeft: diff,
        ));
      }
    }

    // 2. 自訂日期與手帳備忘
    for (final c in customDates) {
      final target = _resolveCustom(c, base);
      if (target == null) continue;
      final diff = calendarDaysBetween(base, target);
      if (diff < 0) continue;
      items.add(CountdownItem(
        id: c.id,
        title: c.title,
        subtitle:
            '${c.calendarType == 'lunar' ? '農曆' : '國曆'} ${target.month}/${target.day}',
        date: target,
        daysLeft: diff,
        pinned: c.pinned,
      ));
    }

    items.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return a.daysLeft.compareTo(b.daysLeft);
    });
    return items.take(maxItems).toList();
  }

  /// 解析自訂日期在 `base` 之後（含當日）的最近發生日。
  ///
  /// 農曆檢查 `base.year - 1` 起至 `base.year + 1`，確保每年 1–2 月春節前
  /// 仍能正確找到尚未到來的農曆 11–12 月生日或紀念日。
  static DateTime? _resolveCustom(CustomDateRef c, DateTime base) {
    try {
      if (!c.repeatYearly && c.year != null) {
        if (c.calendarType == 'solar') {
          final maxDay = DateTime(c.year!, c.month + 1, 0).day;
          if (c.day < 1 || c.day > maxDay) return null;
          return DateTime(c.year!, c.month, c.day);
        }
        final lm = LunarMonth.fromYm(c.year!, c.isLeapMonth ? -c.month : c.month);
        if (lm == null) return null;
        final day = (c.day == 30 && lm.getDayCount() == 29) ? 29 : c.day;
        final s = Lunar.fromYmd(
          c.year!,
          c.isLeapMonth ? -c.month : c.month,
          day,
        ).getSolar();
        return DateTime(s.getYear(), s.getMonth(), s.getDay());
      }

      if (c.calendarType == 'solar') {
        for (final y in [base.year, base.year + 1]) {
          final maxDay = DateTime(y, c.month + 1, 0).day;
          // 2/29 遇到平年時調整為 2/28，避免 Dart 自動溢位為 3/1
          final safeDay = c.day.clamp(1, maxDay);
          final d = DateTime(y, c.month, safeDay);
          if (!d.isBefore(base)) return d;
        }
        return null;
      }

      for (final y in [base.year - 1, base.year, base.year + 1]) {
        final lm = LunarMonth.fromYm(y, c.isLeapMonth ? -c.month : c.month);
        if (lm == null) continue;
        final maxDay = lm.getDayCount();
        final day = (c.day == 30 && maxDay == 29) ? 29 : c.day;
        final s = Lunar.fromYmd(y, c.isLeapMonth ? -c.month : c.month, day)
            .getSolar();
        final d = DateTime(s.getYear(), s.getMonth(), s.getDay());
        if (!d.isBefore(base)) return d;
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
