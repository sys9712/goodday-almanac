import 'dart:convert';

import 'package:lunar/lunar.dart';

import '../utils/date_format.dart';

class IcsEvent {
  final String uid;
  final String summary;
  final DateTime date;
  final String description;

  const IcsEvent({
    required this.uid,
    required this.summary,
    required this.date,
    this.description = '',
  });
}

/// 標準 RFC 5545 `.ics` 行事曆產生器＋Google Calendar 深連結
class IcsExporter {
  static String _escape(String s) => s
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll('\\', '\\\\')
      .replaceAll(';', r'\;')
      .replaceAll(',', r'\,')
      .replaceAll('\n', r'\n');

  /// 產生跨平台、跨次執行穩定的確定性短雜湊（FNV-1a 32-bit hex），
  /// 取代不保證穩定的 `String.hashCode`，避免重複匯入 `.ics` 產生重複事件。
  static String _stableUidTag(String input) {
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(input)) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  /// 將單一農曆日期展開為未來 N 年對應之國曆事件清單（小月 30→29 自動提前）
  static List<IcsEvent> expandLunarYears({
    required String title,
    required int lunarMonth,
    required int lunarDay,
    required int startYear,
    int years = 10,
    bool isLeapMonth = false,
    String note = '',
  }) {
    final events = <IcsEvent>[];
    final tag = _stableUidTag('$title|${isLeapMonth ? 'L' : 'N'}-$lunarMonth-$lunarDay');
    for (var y = startYear; y < startYear + years; y++) {
      try {
        final lm = LunarMonth.fromYm(y, isLeapMonth ? -lunarMonth : lunarMonth);
        if (lm == null) continue;
        final maxDay = lm.getDayCount();
        final targetDay = (lunarDay == 30 && maxDay == 29) ? 29 : lunarDay;
        final solar =
            Lunar.fromYmd(y, isLeapMonth ? -lunarMonth : lunarMonth, targetDay)
                .getSolar();
        final date = DateTime(solar.getYear(), solar.getMonth(), solar.getDay());
        final adjustedNote = (lunarDay == 30 && maxDay == 29)
            ? '（該年農曆小月無三十，自動調整為廿九）$note'
            : note;
        events.add(IcsEvent(
          uid: 'goodday-lunar-$y-$lunarMonth-$lunarDay-$tag@goodday.local',
          summary: title,
          date: date,
          description: adjustedNote,
        ));
      } catch (_) {
        // 該年無對應閏月時略過
      }
    }
    return events;
  }

  /// 產生標準 VCALENDAR / `.ics` 內容（CRLF 換行符合 Google/Apple Calendar 規範）
  static String buildIcs(List<IcsEvent> events, {String calendarName = '看好日'}) {
    final sb = StringBuffer()
      ..write('BEGIN:VCALENDAR\r\n')
      ..write('VERSION:2.0\r\n')
      ..write('PRODID:-//GoodDay Almanac//ZH-TW\r\n')
      ..write('CALSCALE:GREGORIAN\r\n')
      ..write('X-WR-CALNAME:${_escape(calendarName)}\r\n');

    final stamp = formatCompactDate(DateTime.now().toUtc());
    for (final e in events) {
      final start = formatCompactDate(e.date);
      final end = formatCompactDate(addCalendarDays(e.date, 1));
      sb
        ..write('BEGIN:VEVENT\r\n')
        ..write('UID:${e.uid}\r\n')
        ..write('DTSTAMP:${stamp}T000000Z\r\n')
        ..write('DTSTART;VALUE=DATE:$start\r\n')
        ..write('DTEND;VALUE=DATE:$end\r\n')
        ..write('SUMMARY:${_escape(e.summary)}\r\n');
      if (e.description.isNotEmpty) {
        sb.write('DESCRIPTION:${_escape(e.description)}\r\n');
      }
      sb.write('END:VEVENT\r\n');
    }
    sb.write('END:VCALENDAR\r\n');
    return sb.toString();
  }

  /// 單筆 Google Calendar URL 深連結範本（無須 OAuth / 後端）
  static Uri googleCalendarUrl({
    required String title,
    required DateTime date,
    String details = '',
  }) {
    final start = formatCompactDate(date);
    final end = formatCompactDate(addCalendarDays(date, 1));
    return Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': title,
      'dates': '$start/$end',
      if (details.isNotEmpty) 'details': details,
    });
  }
}
