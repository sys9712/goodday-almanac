import 'calligraphy_colophon_time.dart';

enum ColophonStyle {
  concise('簡明式'),
  classic('典雅式'),
  fullTraditional('完整古風式'),
  festival('節日專用式');

  final String label;
  const ColophonStyle(this.label);
}

enum DayDisplayMode {
  none('不顯示日'),
  sanHuan('三浣記日'),
  lunarPhase('月相優先'),
  festival('節日別稱'),
  lunarDay('農曆日'),
  ganZhiDay('干支日');

  final String label;
  const DayDisplayMode(this.label);
}

class ColophonOptions {
  final int lunarYearGanzhiIndex; // 1–60
  final int lunarMonth; // 1–12
  final int lunarDay; // 1–30
  final int daysInMonth; // 29 或 30
  final bool isLeapMonth;
  final String? dayGanZhi; // 例：甲子
  final String? solarTerm; // 例：冬至
  final ColophonStyle style;
  final DayDisplayMode dayMode;
  final String? selectedMonthAlias;
  final String? selectedDayAlias;
  final bool includeSuiCi; // 是否加上「歲次」
  final bool includeYearChar; // 是否加上「年」
  final bool includeSolarTerm; // 當日有節氣時是否附註節氣
  final String? verb; // 例：書、題、畫、寫、錄、作、誌、敬書
  final String? author; // 選填署名／字號

  const ColophonOptions({
    required this.lunarYearGanzhiIndex,
    required this.lunarMonth,
    required this.lunarDay,
    required this.daysInMonth,
    this.isLeapMonth = false,
    this.dayGanZhi,
    this.solarTerm,
    this.style = ColophonStyle.classic,
    this.dayMode = DayDisplayMode.sanHuan,
    this.selectedMonthAlias,
    this.selectedDayAlias,
    this.includeSuiCi = false,
    this.includeYearChar = false,
    this.includeSolarTerm = false,
    this.verb,
    this.author,
  });

  ColophonOptions copyWith({
    ColophonStyle? style,
    DayDisplayMode? dayMode,
    String? selectedMonthAlias,
    bool clearSelectedMonthAlias = false,
    String? selectedDayAlias,
    bool clearSelectedDayAlias = false,
    bool? includeSuiCi,
    bool? includeYearChar,
    bool? includeSolarTerm,
    String? verb,
    bool clearVerb = false,
    String? author,
    bool clearAuthor = false,
  }) {
    return ColophonOptions(
      lunarYearGanzhiIndex: lunarYearGanzhiIndex,
      lunarMonth: lunarMonth,
      lunarDay: lunarDay,
      daysInMonth: daysInMonth,
      isLeapMonth: isLeapMonth,
      dayGanZhi: dayGanZhi,
      solarTerm: solarTerm,
      style: style ?? this.style,
      dayMode: dayMode ?? this.dayMode,
      selectedMonthAlias: clearSelectedMonthAlias
          ? null
          : (selectedMonthAlias ?? this.selectedMonthAlias),
      selectedDayAlias: clearSelectedDayAlias
          ? null
          : (selectedDayAlias ?? this.selectedDayAlias),
      includeSuiCi: includeSuiCi ?? this.includeSuiCi,
      includeYearChar: includeYearChar ?? this.includeYearChar,
      includeSolarTerm: includeSolarTerm ?? this.includeSolarTerm,
      verb: clearVerb ? null : (verb ?? this.verb),
      author: clearAuthor ? null : (author ?? this.author),
    );
  }
}

class ColophonVariant {
  final String label;
  final String text;
  final ColophonOptions options;

  const ColophonVariant({
    required this.label,
    required this.text,
    required this.options,
  });
}

class ColophonGenerator {
  final ColophonTimeData data;

  const ColophonGenerator(this.data);

  String generate(ColophonOptions opts) {
    final ganzhi = data.sexagenaryCycle
        .firstWhere(
          (e) => e.index == opts.lunarYearGanzhiIndex,
          orElse: () => data.sexagenaryCycle.first,
        )
        .ganzhi;

    final yearPrefix = opts.includeSuiCi
        ? '歲次$ganzhi${opts.includeYearChar ? '年' : ''}'
        : '$ganzhi${opts.includeYearChar ? '年' : ''}';

    final monthEntry = data.getMonth(opts.lunarMonth);
    final rawMonthLabel = opts.selectedMonthAlias ??
        monthEntry?.seasonOrder ??
        monthEntry?.name ??
        '${opts.lunarMonth}月';
    final monthLabel = opts.isLeapMonth ? '閏$rawMonthLabel' : rawMonthLabel;

    final termSuffix = (opts.includeSolarTerm &&
            opts.solarTerm != null &&
            opts.solarTerm!.trim().isNotEmpty)
        ? opts.solarTerm!.trim()
        : '';

    // 節日專用式
    if (opts.style == ColophonStyle.festival) {
      final festivals = data.getSpecialDateAliases(
        opts.lunarMonth,
        opts.lunarDay,
        daysInMonth: opts.daysInMonth,
      );
      if (festivals.isNotEmpty) {
        final fName = opts.selectedDayAlias != null &&
                festivals.contains(opts.selectedDayAlias)
            ? opts.selectedDayAlias!
            : festivals.first;
        return _appendTail('$yearPrefix$termSuffix$fName', opts);
      }
    }

    // 簡明式：僅年 + 月（可選附註節氣）
    if (opts.style == ColophonStyle.concise ||
        opts.dayMode == DayDisplayMode.none) {
      return _appendTail('$yearPrefix$monthLabel$termSuffix', opts);
    }

    // 日期部分
    String dayText = '';
    switch (opts.dayMode) {
      case DayDisplayMode.lunarPhase:
        final phases = data.getLunarPhaseAliases(
          opts.lunarDay,
          daysInMonth: opts.daysInMonth,
        );
        if (phases.isNotEmpty) {
          final p = opts.selectedDayAlias != null &&
                  phases.contains(opts.selectedDayAlias)
              ? opts.selectedDayAlias!
              : phases.first;
          dayText = (p.length == 1) ? '$p日' : p;
        } else {
          dayText = _extractSanHuanPart(opts.lunarDay);
        }
        break;
      case DayDisplayMode.festival:
        final festivals = data.getSpecialDateAliases(
          opts.lunarMonth,
          opts.lunarDay,
          daysInMonth: opts.daysInMonth,
        );
        if (festivals.isNotEmpty) {
          dayText = opts.selectedDayAlias != null &&
                  festivals.contains(opts.selectedDayAlias)
              ? opts.selectedDayAlias!
              : festivals.first;
        } else {
          dayText = _extractSanHuanPart(opts.lunarDay);
        }
        break;
      case DayDisplayMode.sanHuan:
        dayText = opts.style == ColophonStyle.fullTraditional
            ? _extractSanHuanFullPart(opts.lunarMonth, opts.lunarDay)
            : _extractSanHuanPart(opts.lunarDay);
        break;
      case DayDisplayMode.lunarDay:
        dayText = ColophonTimeData.formatLunarDay(opts.lunarDay);
        break;
      case DayDisplayMode.ganZhiDay:
        final dz = opts.dayGanZhi?.replaceAll('日', '').trim() ?? '';
        dayText = dz.isNotEmpty
            ? '$dz日'
            : ColophonTimeData.formatLunarDay(opts.lunarDay);
        break;
      case DayDisplayMode.none:
        break;
    }

    return _appendTail('$yearPrefix$monthLabel$termSuffix$dayText', opts);
  }

  /// 依同一日期產生多種常見落款組合，方便一次瀏覽、套用或複製
  List<ColophonVariant> buildVariants(ColophonOptions base) {
    final monthEntry = data.getMonth(base.lunarMonth);
    final seasonEntry = data.getSeason(base.lunarMonth);
    final phases = data.getLunarPhaseAliases(
      base.lunarDay,
      daysInMonth: base.daysInMonth,
    );
    final festivals = data.getSpecialDateAliases(
      base.lunarMonth,
      base.lunarDay,
      daysInMonth: base.daysInMonth,
    );

    final candidates = <(String, ColophonOptions)>[
      (
        '典雅三浣',
        base.copyWith(
          style: ColophonStyle.classic,
          dayMode: DayDisplayMode.sanHuan,
          selectedMonthAlias: monthEntry?.seasonOrder,
          clearSelectedDayAlias: true,
        ),
      ),
      (
        '完整古風',
        base.copyWith(
          style: ColophonStyle.fullTraditional,
          dayMode: DayDisplayMode.sanHuan,
          includeSuiCi: true,
          selectedMonthAlias: monthEntry?.name,
          clearSelectedDayAlias: true,
        ),
      ),
      (
        '簡明四季',
        base.copyWith(
          style: ColophonStyle.concise,
          dayMode: DayDisplayMode.none,
          selectedMonthAlias: monthEntry?.seasonOrder,
          clearSelectedDayAlias: true,
        ),
      ),
      if (monthEntry != null && monthEntry.aliases.isNotEmpty)
        (
          '月份雅稱',
          base.copyWith(
            style: ColophonStyle.classic,
            dayMode: DayDisplayMode.lunarDay,
            selectedMonthAlias: monthEntry.aliases.first,
            clearSelectedDayAlias: true,
          ),
        ),
      if (monthEntry != null)
        (
          '月建紀月',
          base.copyWith(
            style: ColophonStyle.classic,
            dayMode: DayDisplayMode.ganZhiDay,
            selectedMonthAlias: monthEntry.yuejian,
            clearSelectedDayAlias: true,
          ),
        ),
      if (monthEntry?.twelvePitch != null)
        (
          '十二律呂',
          base.copyWith(
            style: ColophonStyle.concise,
            dayMode: DayDisplayMode.none,
            includeSuiCi: true,
            selectedMonthAlias: monthEntry!.twelvePitch,
            clearSelectedDayAlias: true,
          ),
        ),
      if (seasonEntry != null && seasonEntry.aliases.isNotEmpty)
        (
          '季節雅稱',
          base.copyWith(
            style: ColophonStyle.concise,
            dayMode: DayDisplayMode.none,
            selectedMonthAlias: seasonEntry.aliases.first,
            clearSelectedDayAlias: true,
          ),
        ),
      if (phases.isNotEmpty)
        (
          '月相記日',
          base.copyWith(
            style: ColophonStyle.classic,
            dayMode: DayDisplayMode.lunarPhase,
            selectedMonthAlias: monthEntry?.seasonOrder,
            selectedDayAlias: phases.first,
          ),
        ),
      if (festivals.isNotEmpty)
        (
          '節日專用',
          base.copyWith(
            style: ColophonStyle.festival,
            dayMode: DayDisplayMode.festival,
            selectedDayAlias: festivals.first,
          ),
        ),
    ];

    final seen = <String>{};
    final result = <ColophonVariant>[];
    for (final (label, opts) in candidates) {
      final text = generate(opts);
      if (seen.add(text)) {
        result.add(ColophonVariant(label: label, text: text, options: opts));
      }
    }
    return result;
  }

  /// 簡化三浣（例：上浣、中浣、下浣）
  String _extractSanHuanPart(int lunarDay) {
    final huan = data.dateFormats.sanHuan.firstWhere(
      (h) => lunarDay >= h.minDay && lunarDay <= h.maxDay,
      orElse: () => data.dateFormats.sanHuan.first,
    );
    return huan.label;
  }

  /// 完整三浣之X日（去除重複的月份前綴）
  String _extractSanHuanFullPart(int lunarMonth, int lunarDay) {
    final full = data.formatSanHuan(lunarMonth, lunarDay);
    final monthName = data.getMonth(lunarMonth)?.name ?? '$lunarMonth月';
    return full.replaceFirst(monthName, '');
  }

  String _appendTail(String base, ColophonOptions opts) {
    final author = opts.author?.trim() ?? '';
    final verb = opts.verb?.trim() ?? '';
    if (author.isEmpty && verb.isEmpty) return base;
    if (author.isEmpty) return '$base$verb';
    if (verb.isEmpty) return '$base $author';
    return '$base $author$verb';
  }
}
