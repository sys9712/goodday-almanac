import 'package:flutter/foundation.dart';

/// 單一時辰吉凶資料
@immutable
class HourFortune {
  final String hourBranch;
  final String timeRange;
  final String ganZhi;
  final String fortune;
  final List<String> yi;
  final List<String> ji;

  const HourFortune({
    required this.hourBranch,
    required this.timeRange,
    required this.ganZhi,
    required this.fortune,
    required this.yi,
    required this.ji,
  });
}

/// 單日完整農民曆資料契約（1900–2100 年離線計算）
@immutable
class DayAlmanac {
  final DateTime solarDate;
  final String solarDateText;
  final String weekdayText;
  final int lunarYear;
  final int lunarMonth;
  final int lunarDay;
  final bool isLeapMonth;
  final String lunarDateText;
  final String yearGanZhi;
  final String monthGanZhi;
  final String dayGanZhi;
  final String zodiac;
  final String? solarTerm;
  final String? solarTermTime;
  final String nextSolarTermHint;
  final String chongSha;
  final String jianChu;
  final String xingXiu;
  final String pengZu;
  final String taiShen;
  final String luckyDirections;
  final String dayTianShen;
  final String dayTianShenLuck;
  final String moonPhase;
  final List<String> yi;
  final List<String> ji;
  final List<HourFortune> hours;

  const DayAlmanac({
    required this.solarDate,
    required this.solarDateText,
    required this.weekdayText,
    required this.lunarYear,
    required this.lunarMonth,
    required this.lunarDay,
    required this.isLeapMonth,
    required this.lunarDateText,
    required this.yearGanZhi,
    required this.monthGanZhi,
    required this.dayGanZhi,
    required this.zodiac,
    required this.solarTerm,
    required this.solarTermTime,
    required this.nextSolarTermHint,
    required this.chongSha,
    required this.jianChu,
    required this.xingXiu,
    required this.pengZu,
    required this.taiShen,
    required this.luckyDirections,
    required this.dayTianShen,
    required this.dayTianShenLuck,
    required this.moonPhase,
    required this.yi,
    required this.ji,
    required this.hours,
  });
}
