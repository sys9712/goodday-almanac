/// 連假與請假攻略單筆建議
class LeavePlan {
  final DateTime startDate;
  final DateTime endDate;
  final int leaveDays;
  final int totalOffDays;
  final List<DateTime> leaveDates;
  final String label;

  const LeavePlan({
    required this.startDate,
    required this.endDate,
    required this.leaveDays,
    required this.totalOffDays,
    required this.leaveDates,
    required this.label,
  });

  double get ratio => leaveDays == 0 ? totalOffDays.toDouble() : totalOffDays / leaveDays;
}

/// 連假與請假攻略計算機（依據年度國定假日與補班日）
class LeaveOptimizer {
  static List<LeavePlan> compute({
    required int year,
    required Set<String> holidayDates,
    Set<String> makeupDates = const {},
    int maxLeaveDays = 4,
    int maxResults = 10,
  }) {
    final start = DateTime(year, 1, 1);
    final end = DateTime(year, 12, 31);
    final days = <DateTime>[];
    final isOff = <bool>[];
    for (var cur = start; !cur.isAfter(end); cur = cur.add(const Duration(days: 1))) {
      final key = _fmt(cur);
      final weekend = cur.weekday == DateTime.saturday || cur.weekday == DateTime.sunday;
      days.add(cur);
      isOff.add((weekend && !makeupDates.contains(key)) || holidayDates.contains(key));
    }

    final candidates = <LeavePlan>[];
    for (var i = 0; i < days.length; i++) {
      if (!isOff[i]) continue;
      // 只有從連續假期開頭開始檢查（避免重複切段）
      if (i > 0 && isOff[i - 1]) continue;

      var leaveCount = 0;
      final leaveDates = <DateTime>[];
      var endIdx = i;
      for (var j = i; j < days.length; j++) {
        if (!isOff[j]) {
          if (leaveCount >= maxLeaveDays) break;
          leaveCount++;
          leaveDates.add(days[j]);
        }
        endIdx = j;
      }
      // 去掉尾巴為了湊數多請的平日（只保留真的接到假期的請假）
      while (endIdx > i && !isOff[endIdx]) {
        if (leaveDates.isNotEmpty && leaveDates.last == days[endIdx]) {
          leaveDates.removeLast();
          leaveCount--;
        }
        endIdx--;
      }

      final totalOff = endIdx - i + 1;
      if (leaveCount > 0 && totalOff >= 4 && leaveCount <= maxLeaveDays) {
        candidates.add(LeavePlan(
          startDate: days[i],
          endDate: days[endIdx],
          leaveDays: leaveCount,
          totalOffDays: totalOff,
          leaveDates: List.unmodifiable(leaveDates),
          label: '請 $leaveCount 休 $totalOff',
        ));
      }
    }

    // 依槓桿比與總休假排序，過濾完全重疊的區間
    candidates.sort((a, b) {
      final byTotal = b.totalOffDays.compareTo(a.totalOffDays);
      if (byTotal != 0) return byTotal;
      return b.ratio.compareTo(a.ratio);
    });

    final picked = <LeavePlan>[];
    for (final c in candidates) {
      final overlaps = picked.any(
        (p) => !c.endDate.isBefore(p.startDate) && !c.startDate.isAfter(p.endDate),
      );
      if (!overlaps) {
        picked.add(c);
        if (picked.length >= maxResults) break;
      }
    }
    picked.sort((a, b) => a.startDate.compareTo(b.startDate));
    return picked;
  }

  static String formatForLine(int year, List<LeavePlan> plans) {
    final sb = StringBuffer()..writeln('【看好日 · $year 請假連休攻略】');
    if (plans.isEmpty) {
      sb.writeln('尚未載入 $year 年假日資料。');
      return sb.toString().trim();
    }
    for (final p in plans) {
      final leaveTxt = p.leaveDates.map((d) => '${d.month}/${d.day}').join('、');
      sb.writeln(
        '• ${p.label}：${p.startDate.month}/${p.startDate.day}–${p.endDate.month}/${p.endDate.day}'
        '（請 $leaveTxt）',
      );
    }
    return sb.toString().trim();
  }

  static String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
