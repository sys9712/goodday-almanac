import '../models/day_almanac.dart';

/// 書畫與藝文落款日期生成器
class ColophonFormatter {
  static const _seasonAliases = [
    '孟春', '仲春', '季春',
    '孟夏', '仲夏', '季夏',
    '孟秋', '仲秋', '季秋',
    '孟冬', '仲冬', '季冬',
  ];

  static const _monthAliases = [
    '端月', '杏月', '桃月', '梅月', '蒲月', '荷月',
    '巧月', '桂月', '菊月', '陽月', '葭月', '嘉平月',
  ];

  static String dayAlias(int lunarDay) {
    if (lunarDay == 1) return '朔日';
    if (lunarDay == 15) return '望日';
    if (lunarDay == 16) return '既望';
    if (lunarDay >= 29) return '晦日';
    return '吉日';
  }

  static List<String> buildFormats(DayAlmanac d) {
    final idx = (d.lunarMonth - 1).clamp(0, 11);
    final season = _seasonAliases[idx];
    final mAlias = _monthAliases[idx];
    final dAlias = dayAlias(d.lunarDay);
    final yr = d.yearGanZhi.replaceAll('年', '');

    return [
      '歲次$yr$season$dAlias',
      '$yr年$mAlias$dAlias',
      '歲次$yr年 ${d.lunarDateText}',
      '$yr $season ${d.dayGanZhi}',
    ];
  }
}
