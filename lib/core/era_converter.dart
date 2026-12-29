import 'package:lunar/lunar.dart';

import '../utils/s2t.dart';
import 'almanac_engine.dart';

class EraResult {
  final int solarYear;
  final String rocText;
  final String ganZhiYear;
  final String zodiac;

  const EraResult({
    required this.solarYear,
    required this.rocText,
    required this.ganZhiYear,
    required this.zodiac,
  });
}

/// 文史年代雙向換算（西元 ⇄ 民國 ⇄ 干支／生肖，範圍 1900–2100）
class EraConverter {
  static EraResult fromSolarYear(int year) {
    final safeYear = year.clamp(AlmanacEngine.minYear, AlmanacEngine.maxYear);
    final roc = safeYear - 1911;
    final rocText = roc >= 1 ? '民國 $roc 年' : '民國前 ${1 - roc} 年';
    // 取年中（7 月 1 日）避免立春／春節前跨年干支混淆，僅讀取年干支與生肖以節省運算
    final lunar = Solar.fromYmd(safeYear, 7, 1).getLunar();
    return EraResult(
      solarYear: safeYear,
      rocText: rocText,
      ganZhiYear: '${toTraditionalChinese(lunar.getYearInGanZhi())}年',
      zodiac: toTraditionalChinese(lunar.getYearShengXiao()),
    );
  }

  /// 民國年轉西元（rocYear = 1 -> 1912；rocYear <= 0 -> 民國前）
  static EraResult fromRocYear(int rocYear, {bool beforeRepublic = false}) {
    final solar = beforeRepublic ? 1912 - rocYear : 1911 + rocYear;
    return fromSolarYear(solar);
  }

  /// 列出區間內所有符合該干支之西元年份（例如：「丙午」→ [1906, 1966, 2026, 2086]）
  static List<EraResult> findByGanZhi(String ganZhi) {
    final q = ganZhi.trim().replaceAll('年', '');
    if (q.isEmpty) return const [];
    final hits = <EraResult>[];
    for (var y = AlmanacEngine.minYear; y <= AlmanacEngine.maxYear; y++) {
      final lunar = Solar.fromYmd(y, 7, 1).getLunar();
      final gz = toTraditionalChinese(lunar.getYearInGanZhi());
      if (gz.startsWith(q)) {
        hits.add(fromSolarYear(y));
      }
    }
    return hits;
  }
}
