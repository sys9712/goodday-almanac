import 'package:lunar/lunar.dart';

import '../models/day_almanac.dart';
import 'almanac_engine.dart';

enum FastingKind {
  firstFifteenth('初一十五'),
  zuoya('做牙（初二十六）'),
  tianshe('天赦日'),
  sixFasting('六齋日'),
  tenFasting('十齋日');

  final String label;
  const FastingKind(this.label);
}

class FastingEntry {
  final DayAlmanac day;
  final List<FastingKind> kinds;
  final String tag;

  const FastingEntry({
    required this.day,
    required this.kinds,
    required this.tag,
  });
}

/// 年度拜拜與齋期清單篩選器（初一十五、做牙、天赦日、六齋日、十齋日）
class FastingFilter {
  static const Set<int> _sixDays = {8, 14, 15, 23, 29, 30};
  static const Set<int> _tenDays = {1, 8, 14, 15, 18, 23, 24, 28, 29, 30};

  /// 天赦日：春戊寅、夏甲午、秋戊申、冬甲子
  static bool isTianSheDay(DateTime date) {
    final lunar = Solar.fromYmdHms(date.year, date.month, date.day, 12, 0, 0).getLunar();
    final dayGz = lunar.getDayInGanZhi();
    final m = lunar.getMonth().abs();
    if (m >= 1 && m <= 3) return dayGz == '戊寅';
    if (m >= 4 && m <= 6) return dayGz == '甲午';
    if (m >= 7 && m <= 9) return dayGz == '戊申';
    return dayGz == '甲子';
  }

  static List<FastingEntry> filterYear(
    int year, {
    required Set<FastingKind> selectedKinds,
  }) {
    final results = <FastingEntry>[];
    final start = DateTime(year, 1, 1);
    final end = DateTime(year, 12, 31);
    for (var cur = start; !cur.isAfter(end); cur = cur.add(const Duration(days: 1))) {
      final d = AlmanacEngine.getDay(cur);
      final kinds = <FastingKind>[];
      final tags = <String>[];

      if (selectedKinds.contains(FastingKind.firstFifteenth) &&
          (d.lunarDay == 1 || d.lunarDay == 15)) {
        kinds.add(FastingKind.firstFifteenth);
        tags.add(d.lunarDay == 1 ? '初一' : '十五');
      }
      if (selectedKinds.contains(FastingKind.zuoya) &&
          (d.lunarDay == 2 || d.lunarDay == 16)) {
        kinds.add(FastingKind.zuoya);
        tags.add(d.lunarMonth == 2 && d.lunarDay == 2
            ? '頭牙'
            : (d.lunarMonth == 12 && d.lunarDay == 16 ? '尾牙' : '做牙'));
      }
      if (selectedKinds.contains(FastingKind.tianshe) && isTianSheDay(cur)) {
        kinds.add(FastingKind.tianshe);
        tags.add('天赦日');
      }
      if (selectedKinds.contains(FastingKind.sixFasting) &&
          _sixDays.contains(d.lunarDay)) {
        kinds.add(FastingKind.sixFasting);
        tags.add('六齋日');
      }
      if (selectedKinds.contains(FastingKind.tenFasting) &&
          _tenDays.contains(d.lunarDay)) {
        kinds.add(FastingKind.tenFasting);
        tags.add('十齋日');
      }

      if (kinds.isNotEmpty) {
        results.add(FastingEntry(day: d, kinds: kinds, tag: tags.join('・')));
      }
    }
    return results;
  }
}
