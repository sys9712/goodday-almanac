import 'package:flutter_test/flutter_test.dart';
import 'package:goodday_almanac/core/almanac_engine.dart';

void main() {
  group('AlmanacEngine', () {
    test('returns accurate core fields and 12 hours for a normal date', () {
      final d = AlmanacEngine.getDay(DateTime(2026, 12, 24));
      expect(d.lunarYear, 2026);
      expect(d.lunarMonth, 11);
      expect(d.lunarDay, 16);
      expect(d.hours.length, 12);
      expect(d.yearGanZhi, '丙午年');
    });

    test('handles leap month correctly (2025 leap 6th month)', () {
      final solar = AlmanacEngine.lunarToSolar(
        year: 2025,
        month: 6,
        day: 1,
        isLeapMonth: true,
      );
      final d = AlmanacEngine.getDay(solar);
      expect(d.isLeapMonth, isTrue);
      expect(d.lunarMonth, 6);
      expect(d.lunarDay, 1);
      expect(d.lunarDateText.startsWith('閏'), isTrue);
    });

    test('switches day pillar at late Zi hour (23:00) vs early Zi hour (00:30)', () {
      final earlyZi = AlmanacEngine.getDayGanZhiAt(DateTime(2026, 12, 24, 0, 30));
      final noon = AlmanacEngine.getDayGanZhiAt(DateTime(2026, 12, 24, 12, 0));
      final lateZi = AlmanacEngine.getDayGanZhiAt(DateTime(2026, 12, 24, 23, 30));
      final nextMorning = AlmanacEngine.getDayGanZhiAt(DateTime(2026, 12, 25, 0, 30));
      expect(earlyZi, noon);
      expect(lateZi, nextMorning);
      expect(lateZi, isNot(noon));
    });

    test('throws AlmanacRangeException outside 1900-2100', () {
      expect(
        () => AlmanacEngine.getDay(DateTime(1899, 12, 31)),
        throwsA(isA<AlmanacRangeException>()),
      );
      expect(
        () => AlmanacEngine.getDay(DateTime(2101, 1, 1)),
        throwsA(isA<AlmanacRangeException>()),
      );
    });

    test('detects winter solstice solar term', () {
      final d = AlmanacEngine.getDay(DateTime(2026, 12, 22));
      expect(d.solarTerm, '冬至');
      expect(d.solarTermTime, isNotNull);
    });

    test('converts lunar outputs to Traditional Chinese across a full year', () {
      const forbidden = [
        '闰', '开', '动', '纳', '会', '惊', '蛰', '谷', '满', '财', '冲', '发',
        '订', '迁', '墙', '扫', '饰', '盖', '仓', '竖', '补', '经', '络', '酿',
        '龙', '马', '鸡', '猪', '贵', '阳', '阴', '气', '节', '时', '门', '历',
        '馀', '诸', '佣',
      ];
      for (var m = 1; m <= 12; m++) {
        final d = AlmanacEngine.getDay(DateTime(2026, m, 15));
        final allText = [
          d.lunarDateText,
          d.chongSha,
          d.jianChu,
          d.xingXiu,
          d.pengZu,
          d.taiShen,
          d.luckyDirections,
          d.moonPhase,
          d.nextSolarTermHint,
          ...d.yi,
          ...d.ji,
          ...d.hours.map((h) => '${h.ganZhi}${h.fortune}'),
        ].join('|');
        for (final ch in forbidden) {
          expect(allText.contains(ch), isFalse, reason: 'Found simplified $ch on 2026-$m-15: $allText');
        }
      }
    });
  });
}
