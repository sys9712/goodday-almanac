import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// 書畫落款時間離線資料表（對應 assets/data/calligraphy_colophon_time.json）
class ColophonTimeData {
  final List<String> stems;
  final List<String> branches;
  final List<SexagenaryEntry> sexagenaryCycle;
  final List<SeasonEntry> seasons;
  final List<MonthEntry> months;
  final DateFormats dateFormats;

  const ColophonTimeData({
    required this.stems,
    required this.branches,
    required this.sexagenaryCycle,
    required this.seasons,
    required this.months,
    required this.dateFormats,
  });

  factory ColophonTimeData.fromJson(Map<String, dynamic> json) {
    return ColophonTimeData(
      stems: List<String>.from(json['stems'] as List),
      branches: List<String>.from(json['branches'] as List),
      sexagenaryCycle: (json['sexagenaryCycle'] as List)
          .map((e) => SexagenaryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      seasons: (json['seasons'] as List)
          .map((e) => SeasonEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      months: (json['months'] as List)
          .map((e) => MonthEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      dateFormats:
          DateFormats.fromJson(json['dateFormats'] as Map<String, dynamic>),
    );
  }

  /// 從 Flutter assets 載入離線 JSON 資料
  static Future<ColophonTimeData> loadFromAssets({
    String assetPath = 'assets/data/calligraphy_colophon_time.json',
  }) async {
    final raw = await rootBundle.loadString(assetPath);
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return ColophonTimeData.fromJson(map);
  }

  /// 依干支字串（例如「丙午」「丙午年」）取得六十甲子序號 (1–60)
  int getGanzhiIndex(String yearGanZhi) {
    final normalized = yearGanZhi.replaceAll('年', '').trim();
    for (final e in sexagenaryCycle) {
      if (e.ganzhi == normalized) return e.index;
    }
    return 1;
  }

  /// 依農曆月份 (1–12) 取得月份雅稱資料
  MonthEntry? getMonth(int lunarMonth) {
    for (final m in months) {
      if (m.month == lunarMonth) return m;
    }
    return null;
  }

  /// 依農曆月份 (1–12) 取得季節資料
  SeasonEntry? getSeason(int lunarMonth) {
    for (final s in seasons) {
      if (s.lunarMonths.contains(lunarMonth)) return s;
    }
    return null;
  }

  /// 取得三浣記日（例：正月上浣之四日）
  String formatSanHuan(int lunarMonth, int lunarDay) {
    const dayChars = ['一', '二', '三', '四', '五', '六', '七', '八', '九', '十'];
    final monthName = getMonth(lunarMonth)?.name ?? '$lunarMonth月';
    final huan = dateFormats.sanHuan.firstWhere(
      (h) => lunarDay >= h.minDay && lunarDay <= h.maxDay,
      orElse: () => dateFormats.sanHuan.first,
    );
    final offset = (lunarDay - 1) % 10;
    final dayChar = dayChars[offset];
    return huan.template
        .replaceAll('{monthName}', monthName)
        .replaceAll('{dayChar}', dayChar);
  }

  /// 取得傳統農曆日寫法（例：初一、十五、廿六、三十）
  static String formatLunarDay(int lunarDay) {
    const digits = ['一', '二', '三', '四', '五', '六', '七', '八', '九', '十'];
    if (lunarDay >= 1 && lunarDay <= 10) return '初${digits[lunarDay - 1]}';
    if (lunarDay < 20) return '十${digits[lunarDay - 11]}';
    if (lunarDay == 20) return '二十';
    if (lunarDay < 30) return '廿${digits[lunarDay - 21]}';
    return '三十';
  }

  /// 取得月相別稱（含小月最後一日自動視為「晦」）
  List<String> getLunarPhaseAliases(int lunarDay, {required int daysInMonth}) {
    final isLast = lunarDay == daysInMonth;
    for (final p in dateFormats.lunarPhases) {
      if (p.isLastDay && isLast) return p.aliases;
      if (p.day == lunarDay) return p.aliases;
    }
    return const [];
  }

  /// 取得特殊節日別稱（臘月小月 29 日自動對應除夕）
  List<String> getSpecialDateAliases(
    int lunarMonth,
    int lunarDay, {
    required int daysInMonth,
  }) {
    final lookupDay =
        (lunarMonth == 12 && daysInMonth == 29 && lunarDay == 29)
            ? 30
            : lunarDay;
    for (final d in dateFormats.specialDates) {
      if (d.month == lunarMonth && d.day == lookupDay) return d.aliases;
    }
    return const [];
  }
}

class SexagenaryEntry {
  final int index;
  final String ganzhi;

  const SexagenaryEntry({required this.index, required this.ganzhi});

  factory SexagenaryEntry.fromJson(Map<String, dynamic> json) =>
      SexagenaryEntry(
        index: json['index'] as int,
        ganzhi: json['ganzhi'] as String,
      );
}

class SeasonEntry {
  final String key;
  final String name;
  final List<int> lunarMonths;
  final List<String> orderNames;
  final List<String> aliases;

  const SeasonEntry({
    required this.key,
    required this.name,
    required this.lunarMonths,
    required this.orderNames,
    required this.aliases,
  });

  factory SeasonEntry.fromJson(Map<String, dynamic> json) => SeasonEntry(
        key: json['key'] as String,
        name: json['name'] as String,
        lunarMonths: List<int>.from(json['lunarMonths'] as List),
        orderNames: List<String>.from(json['orderNames'] as List),
        aliases: List<String>.from(json['aliases'] as List),
      );
}

class MonthEntry {
  final int month;
  final String name;
  final String seasonOrder;
  final String yuejian;
  final String? twelvePitch;
  final List<String> aliases;

  const MonthEntry({
    required this.month,
    required this.name,
    required this.seasonOrder,
    required this.yuejian,
    required this.twelvePitch,
    required this.aliases,
  });

  factory MonthEntry.fromJson(Map<String, dynamic> json) => MonthEntry(
        month: json['month'] as int,
        name: json['name'] as String,
        seasonOrder: json['seasonOrder'] as String,
        yuejian: json['yuejian'] as String,
        twelvePitch: json['twelvePitch'] as String?,
        aliases: List<String>.from(json['aliases'] as List),
      );
}

class DateFormats {
  final List<SanHuanEntry> sanHuan;
  final List<LunarPhaseEntry> lunarPhases;
  final List<SpecialDateEntry> specialDates;

  const DateFormats({
    required this.sanHuan,
    required this.lunarPhases,
    required this.specialDates,
  });

  factory DateFormats.fromJson(Map<String, dynamic> json) => DateFormats(
        sanHuan: (json['sanHuan'] as List)
            .map((e) => SanHuanEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        lunarPhases: (json['lunarPhases'] as List)
            .map((e) => LunarPhaseEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        specialDates: (json['specialDates'] as List)
            .map((e) => SpecialDateEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class SanHuanEntry {
  final String key;
  final String label;
  final int minDay;
  final int maxDay;
  final String template;

  const SanHuanEntry({
    required this.key,
    required this.label,
    required this.minDay,
    required this.maxDay,
    required this.template,
  });

  factory SanHuanEntry.fromJson(Map<String, dynamic> json) => SanHuanEntry(
        key: json['key'] as String,
        label: json['label'] as String,
        minDay: json['minDay'] as int,
        maxDay: json['maxDay'] as int,
        template: json['template'] as String,
      );
}

class LunarPhaseEntry {
  final int? day;
  final bool isLastDay;
  final List<String> aliases;

  const LunarPhaseEntry({
    required this.day,
    required this.isLastDay,
    required this.aliases,
  });

  factory LunarPhaseEntry.fromJson(Map<String, dynamic> json) =>
      LunarPhaseEntry(
        day: json['day'] as int?,
        isLastDay: json['isLastDay'] as bool,
        aliases: List<String>.from(json['aliases'] as List),
      );
}

class SpecialDateEntry {
  final int month;
  final int day;
  final List<String> aliases;

  const SpecialDateEntry({
    required this.month,
    required this.day,
    required this.aliases,
  });

  factory SpecialDateEntry.fromJson(Map<String, dynamic> json) =>
      SpecialDateEntry(
        month: json['month'] as int,
        day: json['day'] as int,
        aliases: List<String>.from(json['aliases'] as List),
      );
}
