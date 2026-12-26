import 'package:flutter_test/flutter_test.dart';
import 'package:goodday_almanac/core/almanac_engine.dart';
import 'package:goodday_almanac/core/auspicious_finder.dart';
import 'package:goodday_almanac/core/colophon_formatter.dart';
import 'package:goodday_almanac/core/fasting_filter.dart';
import 'package:goodday_almanac/core/ics_exporter.dart';
import 'package:goodday_almanac/core/leave_optimizer.dart';
import 'package:goodday_almanac/core/quick_search_engine.dart';
import 'package:goodday_almanac/core/variable_festival_calc.dart';
import 'package:goodday_almanac/data/custom_festival_store.dart';

void main() {
  test('VariableFestivalCalc computes Easter 2026 and Thanksgiving 2026 accurately', () {
    expect(VariableFestivalCalc.computeEaster(2026), DateTime(2026, 4, 5));
    expect(VariableFestivalCalc.computeEaster(2027), DateTime(2027, 3, 28));
    expect(VariableFestivalCalc.computeThanksgiving(2026), DateTime(2026, 11, 26));
  });

  test('VariableFestivalCalc resolves lunar 30th day on small month to 29th', () {
    const item = FestivalItem(
      id: 'buddhism_ksitigarbha_birthday',
      category: FestivalCategory.buddhism,
      name: '地藏王菩薩聖誕',
      calendar: 'lunar',
      month: 7,
      day: 30,
    );
    final resolved = VariableFestivalCalc.resolveForYear(item, 2026);
    expect(resolved, isNotNull);
    final d = AlmanacEngine.getDay(resolved!);
    expect(d.lunarMonth, 7);
    expect(d.lunarDay == 29 || d.lunarDay == 30, isTrue);
  });

  test('LeaveOptimizer computes bridge leave plans from holidays', () {
    final plans = LeaveOptimizer.compute(
      year: 2026,
      holidayDates: {'2026-01-01', '2026-06-19', '2026-09-25'},
    );
    expect(plans, isNotEmpty);
    expect(plans.first.totalOffDays, greaterThanOrEqualTo(4));
    expect(LeaveOptimizer.formatForLine(2026, plans), contains('請'));
  });

  test('AuspiciousFinder filters excluded zodiac and formats LINE output', () {
    final q = AuspiciousQuery(
      event: '祈福',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 31),
      excludeZodiac: '馬',
    );
    final hits = AuspiciousFinder.find(q);
    for (final d in hits) {
      expect(d.chongSha.contains('沖馬'), isFalse);
      expect(d.yi.any((y) => y.contains('祈福')), isTrue);
    }
    expect(AuspiciousFinder.formatForLine(q, hits), contains('看好日'));
  });

  test('FastingFilter finds TianShe days and first/fifteenth days', () {
    final list = FastingFilter.filterYear(
      2026,
      selectedKinds: {FastingKind.firstFifteenth, FastingKind.tianshe},
    );
    expect(list.length, greaterThanOrEqualTo(24));
    expect(list.any((e) => e.tag.contains('天赦日')), isTrue);
  });

  test('ColophonFormatter generates traditional formats', () {
    final d = AlmanacEngine.getDay(DateTime(2026, 12, 24));
    final fmts = ColophonFormatter.buildFormats(d);
    expect(fmts.length, 4);
    expect(fmts.first, contains('歲次'));
  });

  test('IcsExporter generates valid RFC 5545 VCALENDAR and Google Calendar URL', () {
    final events = IcsExporter.expandLunarYears(
      title: '外婆生日',
      lunarMonth: 8,
      lunarDay: 15,
      startYear: 2026,
      years: 3,
    );
    expect(events.length, 3);
    final ics = IcsExporter.buildIcs(events);
    expect(ics, contains('BEGIN:VCALENDAR\r\n'));
    expect(ics, contains('BEGIN:VEVENT\r\n'));
    expect(ics, contains('SUMMARY:外婆生日\r\n'));
    expect(ics, contains('END:VCALENDAR\r\n'));

    final uri = IcsExporter.googleCalendarUrl(
      title: '入宅吉日',
      date: DateTime(2026, 12, 26),
    );
    expect(uri.host, 'calendar.google.com');
    expect(uri.queryParameters['dates'], '20261226/20261227');
  });

  test('CustomFestivalStore rejects corrupted JSON and merges safely', () {
    final existing = CustomFestivalData(
      categories: const [
        CustomCategory(id: 'c1', name: '既有', updatedAt: '2026-01-01'),
      ],
      dates: const [
        CustomFestivalEntry(
          id: 'd1',
          categoryId: 'c1',
          title: '原標題',
          calendarType: 'solar',
          month: 5,
          day: 1,
        ),
      ],
    );
    final bad = CustomFestivalStore.validateImport('{bad json', existing);
    expect(bad.valid, isFalse);

    final wrongFormat = CustomFestivalStore.validateImport(
      '{"format":"other","schemaVersion":2}',
      existing,
    );
    expect(wrongFormat.valid, isFalse);

    final validJson = CustomFestivalStore.exportJson(const CustomFestivalData(
      categories: [CustomCategory(id: 'c1', name: '新', updatedAt: '2026-02-01')],
      dates: [
        CustomFestivalEntry(
          id: 'd1',
          categoryId: 'c1',
          title: '覆蓋標題',
          calendarType: 'solar',
          month: 5,
          day: 1,
        ),
      ],
    ));
    final preview = CustomFestivalStore.validateImport(validJson, existing);
    expect(preview.valid, isTrue);
    expect(preview.conflicts, 1);

    final skipped = CustomFestivalStore.merge(
      existing,
      preview.parsed!,
      ImportMergeStrategy.skipDuplicates,
    );
    expect(skipped.dates.first.title, '原標題');

    final overwritten = CustomFestivalStore.merge(
      existing,
      preview.parsed!,
      ImportMergeStrategy.overwrite,
    );
    expect(overwritten.dates.first.title, '覆蓋標題');
  });

  test('QuickSearchEngine resolves solar date, next初一, and event aliases', () {
    final today = DateTime(2026, 12, 26);
    final exact = QuickSearchEngine.search(query: '2027-02-06', today: today);
    expect(exact.first.date, DateTime(2027, 2, 6));

    final firstLunar = QuickSearchEngine.search(query: '下個初一', today: today);
    expect(firstLunar, isNotEmpty);

    final moveWeekend = QuickSearchEngine.search(query: '搬家 週末', today: today);
    for (final hit in moveWeekend) {
      expect(
        hit.date.weekday == DateTime.saturday ||
            hit.date.weekday == DateTime.sunday,
        isTrue,
      );
    }
  });
}
