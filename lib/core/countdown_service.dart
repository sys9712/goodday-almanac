import 'package:lunar/lunar.dart';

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
      final diff = target.difference(base).inDays;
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
      DateTime? target = _resolveCustom(c, base);
      if (target == null) continue;
      final diff = target.difference(base).inDays;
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

  static DateTime? _resolveCustom(CustomDateRef c, DateTime base) {
    try {
      if (!c.repeatYearly && c.year != null) {
        if (c.calendarType == 'solar') return DateTime(c.year!, c.month, c.day);
        final s = Lunar.fromYmd(
          c.year!,
          c.isLeapMonth ? -c.month : c.month,
          c.day,
        ).getSolar();
        return DateTime(s.getYear(), s.getMonth(), s.getDay());
      }
      for (final y in [base.year, base.year + 1]) {
        DateTime d;
        if (c.calendarType == 'solar') {
          d = DateTime(y, c.month, c.day);
        } else {
          final lm = LunarMonth.fromYm(y, c.isLeapMonth ? -c.month : c.month);
          final maxDay = lm?.getDayCount() ?? 29;
          final day = (c.day == 30 && maxDay == 29) ? 29 : c.day;
          final s = Lunar.fromYmd(y, c.isLeapMonth ? -c.month : c.month, day).getSolar();
          d = DateTime(s.getYear(), s.getMonth(), s.getDay());
        }
        if (!d.isBefore(base)) return d;
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
