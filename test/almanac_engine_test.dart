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
  });
}
