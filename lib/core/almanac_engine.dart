import 'package:lunar/lunar.dart';

import '../models/day_almanac.dart';

/// 邊界日期超出 1900–2100 年時拋出之明確例外
class AlmanacRangeException implements Exception {
  final String message;
  const AlmanacRangeException(this.message);

  @override
  String toString() => message;
}

/// 純 Dart `lunar` 套件封裝引擎（零第三方依賴、離線優先、不耦合 UI）
class AlmanacEngine {
  static const int minYear = 1900;
  static const int maxYear = 2100;

  static const _weekdays = ['一', '二', '三', '四', '五', '六', '日'];
  static const _timeRanges = [
    '23:00–00:59',
    '01:00–02:59',
    '03:00–04:59',
    '05:00–06:59',
    '07:00–08:59',
    '09:00–10:59',
    '11:00–12:59',
    '13:00–14:59',
    '15:00–16:59',
    '17:00–18:59',
    '19:00–20:59',
    '21:00–22:59',
  ];

  static void _validateYear(int year) {
    if (year < minYear || year > maxYear) {
      throw AlmanacRangeException(
        '查詢年份超出支援範圍（僅支援 $minYear–$maxYear 年）。',
      );
    }
  }

  /// 取得指定國曆日期之完整農民曆資訊
  static DayAlmanac getDay(DateTime date) {
    _validateYear(date.year);
    final normalized = DateTime(date.year, date.month, date.day);
    final solar = Solar.fromYmdHms(
      normalized.year,
      normalized.month,
      normalized.day,
      12,
      0,
      0,
    );
    final lunar = solar.getLunar();
    final month = lunar.getMonth();
    final isLeap = month < 0;
    final jieQi = lunar.getJieQi();
    String? termTime;
    if (jieQi.isNotEmpty) {
      final jqSolar = lunar.getJieQiTable()[jieQi];
      if (jqSolar != null) {
        final hh = jqSolar.getHour().toString().padLeft(2, '0');
        final mm = jqSolar.getMinute().toString().padLeft(2, '0');
        termTime = '$hh:$mm';
      }
    }

    final nextJq = lunar.getNextJieQi();
    final nextSolar = nextJq.getSolar();
    final nextDate = DateTime(
      nextSolar.getYear(),
      nextSolar.getMonth(),
      nextSolar.getDay(),
    );
    final diffDays = nextDate.difference(normalized).inDays;
    final nextHint = jieQi.isNotEmpty
        ? '今日節氣：$jieQi${termTime != null ? ' ($termTime)' : ''}'
        : '距「${nextJq.getName()}」還有 $diffDays 天';

    final times = lunar.getTimes();
    final hours = <HourFortune>[];
    for (var i = 0; i < 12 && i < times.length; i++) {
      final t = times[i];
      hours.add(HourFortune(
        hourBranch: t.getZhi(),
        timeRange: _timeRanges[i],
        ganZhi: t.getGanZhi(),
        fortune: t.getTianShenLuck(),
        yi: t.getYi(),
        ji: t.getJi(),
      ));
    }

    final lunarDateText =
        '${isLeap ? '閏' : ''}${lunar.getMonthInChinese().replaceAll('闰', '')}月${lunar.getDayInChinese()}';

    final luckyDirs = [
      '財神 ${lunar.getDayPositionCaiDesc()}',
      '喜神 ${lunar.getDayPositionXiDesc()}',
      '福神 ${lunar.getDayPositionFuDesc()}',
    ].join(' · ');

    return DayAlmanac(
      solarDate: normalized,
      solarDateText:
          '${normalized.year} 年 ${normalized.month} 月 ${normalized.day} 日',
      weekdayText: '星期${_weekdays[normalized.weekday - 1]}',
      lunarYear: lunar.getYear(),
      lunarMonth: month.abs(),
      lunarDay: lunar.getDay(),
      isLeapMonth: isLeap,
      lunarDateText: lunarDateText,
      yearGanZhi: '${lunar.getYearInGanZhi()}年',
      monthGanZhi: '${lunar.getMonthInGanZhi()}月',
      dayGanZhi: '${lunar.getDayInGanZhi()}日',
      zodiac: lunar.getYearShengXiao(),
      solarTerm: jieQi.isEmpty ? null : jieQi,
      solarTermTime: termTime,
      nextSolarTermHint: nextHint,
      chongSha: '沖${lunar.getDayChongShengXiao()} 煞${lunar.getDaySha()}',
      jianChu: lunar.getZhiXing(),
      xingXiu: '${lunar.getXiu()}${lunar.getAnimal()}（${lunar.getXiuLuck()}）',
      pengZu: '${lunar.getPengZuGan()} ${lunar.getPengZuZhi()}',
      taiShen: lunar.getDayPositionTai(),
      luckyDirections: luckyDirs,
      dayTianShen: lunar.getDayTianShen(),
      dayTianShenLuck: lunar.getDayTianShenLuck(),
      moonPhase: lunar.getYueXiang(),
      yi: lunar.getDayYi(),
      ji: lunar.getDayJi(),
      hours: hours,
    );
  }

  /// 取得指定時刻的日柱干支（驗證早子時 00:00 與晚子時 23:00）
  static String getDayGanZhiAt(DateTime dateTime) {
    _validateYear(dateTime.year);
    final solar = Solar.fromYmdHms(
      dateTime.year,
      dateTime.month,
      dateTime.day,
      dateTime.hour,
      dateTime.minute,
      dateTime.second,
    );
    // 晚子時（23:00–23:59）以次日日柱計算（lunar EightChar sect 1 規則）
    final eightChar = solar.getLunar().getEightChar();
    eightChar.setSect(1);
    return eightChar.getDay();
  }

  /// 農曆 ⇄ 國曆：將農曆年月日轉為對應國曆 DateTime
  static DateTime lunarToSolar({
    required int year,
    required int month,
    required int day,
    bool isLeapMonth = false,
  }) {
    _validateYear(year);
    final lunar = Lunar.fromYmd(year, isLeapMonth ? -month : month, day);
    final s = lunar.getSolar();
    return DateTime(s.getYear(), s.getMonth(), s.getDay());
  }
}
