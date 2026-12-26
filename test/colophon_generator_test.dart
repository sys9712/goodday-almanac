import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodday_almanac/core/almanac_engine.dart';
import 'package:goodday_almanac/core/calligraphy_colophon_time.dart';
import 'package:goodday_almanac/core/colophon_generator.dart';

void main() {
  late ColophonTimeData data;
  late ColophonGenerator generator;

  setUpAll(() {
    final raw = File('assets/data/calligraphy_colophon_time.json')
        .readAsStringSync();
    data = ColophonTimeData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    generator = ColophonGenerator(data);
  });

  test('JSON corrections and lookup helpers are intact', () {
    expect(data.sexagenaryCycle.length, 60);
    expect(data.sexagenaryCycle.firstWhere((e) => e.index == 56).ganzhi, '己未');
    expect(data.sexagenaryCycle.firstWhere((e) => e.index == 59).ganzhi, '壬戌');
    expect(data.getGanzhiIndex('丙午年'), 43);
    expect(data.getLunarPhaseAliases(3, daysInMonth: 30), contains('朏'));
    expect(data.getLunarPhaseAliases(29, daysInMonth: 29), contains('晦'));
    expect(data.getLunarPhaseAliases(29, daysInMonth: 30), isEmpty);
    expect(
      data.getSpecialDateAliases(12, 29, daysInMonth: 29),
      contains('除夕'),
    );
  });

  test('formatSanHuan and formatLunarDay match calligraphy conventions', () {
    expect(data.formatSanHuan(1, 4), '正月上浣之四日');
    expect(data.formatSanHuan(2, 15), '二月中浣之五日');
    expect(data.formatSanHuan(3, 26), '三月下浣之六日');
    expect(ColophonTimeData.formatLunarDay(1), '初一');
    expect(ColophonTimeData.formatLunarDay(15), '十五');
    expect(ColophonTimeData.formatLunarDay(26), '廿六');
    expect(ColophonTimeData.formatLunarDay(30), '三十');
  });

  test('ColophonGenerator renders all styles, leap month, solar term, and tail',
      () {
    expect(
      generator.generate(const ColophonOptions(
        lunarYearGanzhiIndex: 43,
        lunarMonth: 1,
        lunarDay: 4,
        daysInMonth: 30,
        style: ColophonStyle.concise,
        includeSuiCi: true,
        verb: '書',
      )),
      '歲次丙午孟春書',
    );

    expect(
      generator.generate(const ColophonOptions(
        lunarYearGanzhiIndex: 43,
        lunarMonth: 1,
        lunarDay: 4,
        daysInMonth: 30,
        style: ColophonStyle.fullTraditional,
        dayMode: DayDisplayMode.sanHuan,
        includeSuiCi: true,
        includeYearChar: true,
        selectedMonthAlias: '端月',
        author: '聽雨軒',
        verb: '題',
      )),
      '歲次丙午年端月上浣之四日 聽雨軒題',
    );

    expect(
      generator.generate(const ColophonOptions(
        lunarYearGanzhiIndex: 43,
        lunarMonth: 5,
        lunarDay: 5,
        daysInMonth: 30,
        style: ColophonStyle.festival,
        selectedDayAlias: '端陽',
        verb: '畫',
      )),
      '丙午端陽畫',
    );

    expect(
      generator.generate(const ColophonOptions(
        lunarYearGanzhiIndex: 43,
        lunarMonth: 11,
        lunarDay: 15,
        daysInMonth: 29,
        isLeapMonth: true,
        dayGanZhi: '甲子',
        solarTerm: '冬至',
        includeSolarTerm: true,
        dayMode: DayDisplayMode.ganZhiDay,
      )),
      '丙午閏仲冬冬至甲子日',
    );
  });

  test('buildVariants produces diverse unique options', () {
    final variants = generator.buildVariants(const ColophonOptions(
      lunarYearGanzhiIndex: 43,
      lunarMonth: 8,
      lunarDay: 15,
      daysInMonth: 30,
      dayGanZhi: '庚申',
    ));
    expect(variants.length, greaterThanOrEqualTo(6));
    expect(variants.map((v) => v.text).toSet().length, variants.length);
    expect(variants.any((v) => v.label == '月相記日'), isTrue);
    expect(variants.any((v) => v.label == '節日專用'), isTrue);
  });

  test('AlmanacEngine.daysInLunarMonth returns 29 or 30', () {
    final days = AlmanacEngine.daysInLunarMonth(2026, 12);
    expect(days, anyOf(29, 30));
  });
}
