import 'package:lunar/lunar.dart';

import '../models/day_almanac.dart';
import '../utils/date_format.dart';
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

  // 以二十四節氣劃分四季（lunar 套件原始節氣名為簡體）
  static const Set<String> _springTerms = {'立春', '雨水', '惊蛰', '春分', '清明', '谷雨'};
  static const Set<String> _summerTerms = {'立夏', '小满', '芒种', '夏至', '小暑', '大暑'};
  static const Set<String> _autumnTerms = {'立秋', '处暑', '白露', '秋分', '寒露', '霜降'};

  /// 判斷是否為天赦日（依節氣四季：春戊寅、夏甲午、秋戊申、冬甲子）。
  ///
  /// 必須依立春／立夏／立秋／立冬等節氣區分四季，避免農曆閏月或立春交界
  /// （例如 2025-08-07 立秋閏六月戊申日、2029-02-03 立春臘月甲子日）誤判。
  static bool isTianSheDay(DateTime date, {String? dayGanZhi}) {
    final lunar =
        Solar.fromYmdHms(date.year, date.month, date.day, 12, 0, 0).getLunar();
    final gz = (dayGanZhi ?? lunar.getDayInGanZhi()).replaceAll('日', '');
    final prevTerm = lunar.getPrevJieQi(true).getName();
    if (_springTerms.contains(prevTerm)) return gz == '戊寅';
    if (_summerTerms.contains(prevTerm)) return gz == '甲午';
    if (_autumnTerms.contains(prevTerm)) return gz == '戊申';
    return gz == '甲子';
  }

  static List<FastingEntry> filterYear(
    int year, {
    required Set<FastingKind> selectedKinds,
  }) {
    final results = <FastingEntry>[];
    final start = DateTime(year, 1, 1);
    final end = DateTime(year, 12, 31);
    final checkTianShe = selectedKinds.contains(FastingKind.tianshe);

    for (var cur = start; !cur.isAfter(end); cur = addCalendarDays(cur, 1)) {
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
      if (checkTianShe && isTianSheDay(cur, dayGanZhi: d.dayGanZhi)) {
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
